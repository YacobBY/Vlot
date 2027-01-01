#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""motor.py <plan.json> <uitmap>: Humaneness Voice Large 1.7 (LAION, CC BY 4.0), met veel opnamen tegelijk. acteur.py van Los doet vier keer dezelfde zin; dit bundelt elke zin en elke stem, en is daardoor een paar keer zo vlug.
plan.json: een regel per opname: {"naam", "zaad", "tekst": wat hij zegt (met de spelling voor de r), "doel": zo staat het in het verhaal, "regie", "neutraal", "sec", "cfg", "ref": de stem, of null = bedenk er zelf een}
Een lijst van spreek.py (Los) mag ook: dan komt eruit wat acteur.py zou geven.
Eerst alle klanken (taalmodel op de kaart), dan pas het geluid (codec op de kaart). Uit: <uitmap>/<naam>_<zaad>.wav en log.json. HUMANENESS = de map met venv/ en hf/. BUNDEL = hoeveel hoogstens tegelijk, RUIMTE = hoeveel er in het geheugen past."""
import sys, os, gc, glob, json, time, importlib.util
from pathlib import Path
import torch, soundfile as sf
MAP = Path(os.environ["HUMANENESS"]); snap = Path(glob.glob(f"{MAP}/hf/hub/models--laion--Humaneness-Voice-Large-1.7-GP-DPO-6k/snapshots/*")[0]); codec = glob.glob(f"{MAP}/hf/hub/models--OpenMOSS-Team--MOSS-Audio-Tokenizer-v2/snapshots/*")[0]
def mod(naam, pad): s = importlib.util.spec_from_file_location(naam, pad); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
GELUID, STOP, BUNDEL, DEV = 0.75, 0.25, int(os.environ.get("BUNDEL", 32)), "cuda:0"; RUIMTE = int(os.environ.get("RUIMTE", 22000))      # zoveel tekens passen er samen in het geheugen van 16 GB
ZELFDE = "Use the same speaker as the reference audio. Preserve that speaker's voice identity. "
def masker():
    """Het masker een keer per stap maken en niet in elke laag; en een lege plek links kijkt naar zichzelf, anders komt er NaN uit."""
    oud = {}
    def m(self, attention_mask, query_length, key_length, device):
        if oud.get("am") is attention_mask and oud.get("q") == query_length: return oud["m"]
        if query_length == 1: r = attention_mask[:, None, None, :].bool()
        else:
            k = torch.arange(key_length, device=device); q = torch.arange(query_length, device=device) + key_length - query_length
            r = ((k[None] <= q[:, None])[None, None] & attention_mask[:, None, None, :].bool()) | (k[None] == q[:, None])[None, None]
        oud.update(am=attention_mask, q=query_length, m=r); return r
    return m
@torch.inference_mode()
def zeg(model, proc, rijen, zaad):
    """rijen: (met regie, zonder regie, hoeveel stapjes, hoe sterk), de eerste twee als tekens. Geeft per rij de codes, en of hij zelf klaar was."""
    B, c, n = len(rijen), model.config, int(model.config.n_vq); pad, slot, eind = int(c.audio_pad_token_id), int(c.audio_assistant_slot_token_id), int(c.audio_end_token_id)
    P = [r[k] for k in (0, 1) for r in rijen]; T = max(map(len, P)); mi = torch.full((2 * B, T, n + 1), pad, dtype=torch.long); mi[:, :, 0] = int(c.pad_token_id); am = torch.zeros(2 * B, T, dtype=torch.bool)
    for i, p in enumerate(P): mi[i, T - len(p):] = p; am[i, T - len(p):] = True
    mi, am = mi.to(DEV), am.to(DEV); w = torch.tensor([r[3] for r in rijen], device=DEV)[:, None]; kap = torch.tensor([r[2] + 40 for r in rijen], device=DEV); g = torch.Generator(device=DEV).manual_seed(zaad); pkv, uit = None, []
    klaar = torch.zeros(B, dtype=torch.bool, device=DEV); zelf = klaar.clone(); ld = model.local_transformer.ln_f.weight.dtype
    trek = lambda l, t, p: torch.multinomial(torch.softmax(model._filter_logits(l.float() / t, top_k=50, top_p=p), -1), 1, generator=g)[:, 0]
    with torch.autocast("cuda", dtype=torch.bfloat16):
        for stap in range(int(kap.max())):
            o = model.transformer(input_ids=None, past_key_values=pkv, attention_mask=am, position_ids=None, inputs_embeds=model._build_inputs_embeds(mi), use_cache=True, output_attentions=False, output_hidden_states=False, return_dict=True, cu_seqlens=None, num_sequences=None)
            pkv = o.past_key_values; h, la = model._decode_local_hidden_states_with_cache(model._global_hidden_to_local(o.last_hidden_state[:, -1, :]).to(ld).unsqueeze(1)); h = h[:, -1, :]
            s = model._local_text_candidate_ids(DEV)[trek(model.local_text_lm_head(h[:B]), STOP, 1.)]; zelf |= s.eq(eind) & ~klaar; door = s.eq(slot) & ~klaar & (stap < kap); klaar = ~door
            if not bool(door.any()): break
            K = []
            for k in range(n):
                l = model.audio_lm_heads[k](h).float(); t = trek(l[B:] + w * (l[:B] - l[B:]), GELUID, .95); K.append(t)
                if k + 1 < n: e = model.audio_embeddings[k](t).to(ld); h, la = model._decode_local_hidden_states_with_cache(torch.cat([e, e]).unsqueeze(1), past_key_values=la); h = h[:, -1, :]
            f = torch.stack(K, -1).masked_fill(~door[:, None], pad); uit.append(f); mi = model._build_generation_row(batch_size=2 * B, device=DEV, audio_token_ids=torch.cat([f, f])); dd = torch.cat([door, door]); mi[~dd, 0, 0] = int(c.pad_token_id); am = torch.cat([am, dd[:, None]], 1)
    U = torch.stack(uit, 1); return [(u[~u.eq(pad).all(1)].long().cpu(), bool(z)) for u, z in zip(U, zelf)]
def uitvouwen(plan): return [q for r in plan for q in ([r | {"zaad": z, "los": True} for z in r["zaden"]] if "zaden" in r else [r])]
def verslag(q, p, klaar):
    """een regel voor log.json; een lijst van spreek.py (Los, met "zaden") krijgt terug wat acteur.py zou schrijven"""
    if q.get("los"): return {"naam": q["naam"], "zaad": q["zaad"], "pad": str(p), "klaar": klaar, "tekst": q.get("doel", q["tekst"])} | ({"merk": q["merk"]} if "merk" in q else {})
    return {k: q[k] for k in ("naam", "zaad", "doel", "tekst", "ref", "cfg", "anker") if k in q} | {"pad": str(p), "klaar": klaar}
if __name__ == "__main__":
    plan, uit = uitvouwen(json.load(open(sys.argv[1]))), Path(sys.argv[2]); uit.mkdir(parents=True, exist_ok=True); t0 = time.time(); infer = mod("infer", snap / "infer.py"); model, proc, api = infer.load(snap)
    from transformers import AutoModel
    a = AutoModel.from_pretrained(codec, trust_remote_code=True, codec_weight_dtype="bf16"); hasattr(a, "set_compute_dtype") and a.set_compute_dtype("bf16"); proc.audio_tokenizer = a.to(DEV).eval()
    refs = {r: infer.reference_codes(proc, Path(r)) for r in {q["ref"] for q in plan if q["ref"]}}; a.to("cpu"); torch.cuda.empty_cache(); type(model.transformer.layers[0].self_attn if hasattr(model.transformer, "layers") else model.transformer.h[0].attn)._causal_attention_mask = masker(); print("geladen in", round(time.time() - t0), "s", flush=True)
    def rij(q):
        f = round(q["sec"] * 12.5); v = lambda p: proc([[api.build_user(proc, text=q["tekst"], prompt=p.replace("GENERAL: ", "GENERAL: " + ZELFDE, 1) if q["ref"] else p, frames=f, language="nl", reference=refs.get(q["ref"]))]], mode="generation")["input_ids"][0]; return v(q["regie"]), v(q["neutraal"]), f, float(q["cfg"])
    def veilig(ix, z):
        """Past het toch niet op de kaart, dan in tweeen."""
        try: return zeg(model, proc, [Q[i] for i in ix], z)
        except torch.OutOfMemoryError: print("te groot:", len(ix), flush=True)
        gc.collect(); torch.cuda.empty_cache(); return veilig(ix[:len(ix) // 2], z) + veilig(ix[len(ix) // 2:], z + 7)
    Q = [rij(q) for q in plan]; volg = sorted(range(len(plan)), key=lambda i: (plan[i]["sec"], len(Q[i][0]))); C, rest = {}, volg
    while rest:
        n = 1
        while n < min(BUNDEL, len(rest)) and 2 * (n + 1) * (max(len(Q[i][0]) for i in rest[:n + 1]) + max(Q[i][2] for i in rest[:n + 1]) + 30) <= RUIMTE: n += 1
        ix, rest = rest[:n], rest[n:]; t = time.time(); C |= dict(zip(ix, veilig(ix, 1000 + len(C)))); print(f"{len(C)}/{len(plan)}", n, "tegelijk", round(time.time() - t, 1), "s", round(torch.cuda.max_memory_allocated() / 1e9, 1), "GB", flush=True)
    del model; torch.cuda.empty_cache(); a.to(DEV); log = []; t = time.time(); goed = [i for i in volg if len(C[i][0]) > 2]; sr = int(proc.model_config.sampling_rate)
    def klank(ix):
        """Van codes naar geluid, een stapel tegelijk; past het niet op de kaart, dan in tweeen."""
        try:
            with torch.inference_mode(): return proc.decode_audio_codes([C[i][0].to(DEV) for i in ix], return_stereo=False)
        except torch.OutOfMemoryError: torch.cuda.empty_cache()
        return klank(ix[:len(ix) // 2]) + klank(ix[len(ix) // 2:])
    while goed:
        n = 1
        while n < len(goed) and max(len(C[i][0]) for i in goed[:n + 1]) * (n + 1) <= 3000: n += 1
        ix, goed = goed[:n], goed[n:]
        for i, w in zip(ix, klank(ix)): q = plan[i]; p = uit / f"{q['naam']}_{q['zaad']}.wav"; sf.write(p, w.float().cpu().numpy().reshape(-1), sr, subtype="PCM_16"); log.append(verslag(q, p, C[i][1]))
    json.dump(log, open(uit / "log.half", "w"), ensure_ascii=False, indent=1); os.replace(uit / "log.half", uit / "log.json"); print("geluid in", round(time.time() - t), "s; samen", round(time.time() - t0), "s voor", len(log), "opnamen", flush=True)
