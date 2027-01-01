# SPDX-License-Identifier: GPL-3.0-or-later
class_name Deur
extends Kade
## De sluisdeur van dichtbij (verhaal 2, hoofdstukje 4 en 5): de scheur met zijn straal, het oudste bordje, de rij lichte stenen, en iedereen die komt duwen.
##   d.deur_klaar()                  alles op zijn plaats           d.straal(2)      hoe hard het spuit: 0 tot 3
##   d.buiten("reiger")              hij staat achter de lichte stenen            await d.erheen("reiger")   achteruit naar de deur, en duwen
##   d.niets("reiger")               hij duwt achter de lichte stenen, tegen niets                await d.terug("reiger")
const WIE := {"schildpad": "schildpad", "otter": "otter", "reiger": "reiger@sok", "raaf": "raaf@emmer", "puntkomma": "wezel", "bever": "bever@sluis"}
const DUWT := {"schildpad": "schildpad@duwt", "otter": "otter@duwt", "reiger": "reiger@duwt", "raaf": "raaf@duwt", "puntkomma": "wezel@duwt", "bever": "bever@duwt"}
const TEGEN := {"reiger": Vector2(22, 290), "otter": Vector2(58, 296), "puntkomma": Vector2(98, 290), "jij": Vector2(124, 300), "schildpad": Vector2(156, 287), "raaf": Vector2(200, 292), "bever": Vector2(242, 288)}
const BUITEN := {"reiger": Vector2(26, 356), "otter": Vector2(72, 358), "schildpad": Vector2(150, 357), "raaf": Vector2(198, 356), "bever": Vector2(238, 312), "puntkomma": Vector2(98, 322), "jij": Vector2(128, 318)}
const EMMER := {"schildpad": Vector2(-6, 4), "reiger": Vector2(2, 15)}
const OUD := "Niemand zet de laatste tien stappen naar de sluisdeur"
var oud: Opschrift
var _hard := 1

func deur_klaar(licht := "dag") -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] in ["kijkgat", "lantaarn"])}, true)
	w.toon_ding("emmer", false)
	oud = Opschrift.hang_in(w, Rect2(112, 62, 92, 36), OUD + ".", 13.0, Color("2e2838"))
	oud.z_index = 1
	w.toneel().add_child(Stenen.new())
	if licht == "avond":
		w.zet_licht("avond")
		w.zet_beeld("lantaarn", "lantaarn#aan")
	straal(1)

func zet_oud(erbij: String) -> void:
	if is_instance_valid(oud): oud.zet(OUD + (", " + erbij if erbij != "" else "") + ".")

## 0 = droog, 1 = een straaltje, 2 = een straal, 3 = dik
func straal(hoe: int) -> void:
	if not r.op_plek(): return
	if hoe > _hard and hoe > 1: r.hoor("plons", -4.0)
	_hard = hoe
	r.wereld.toon_ding("straal", hoe > 0)
	if hoe == 0: return
	r.wereld.zet_beeld("straal", "straal" if hoe > 1 else "straal#klein", true)
	var s: Sprite2D = r.wereld.ding("straal")["s"]
	s.scale = Vector2(1.0 if hoe < 3 else 1.7, 1.0)

func spettert(s: float) -> void:
	var t := 0.0
	while t < s and not r.gestopt:
		if _hard > 0: r.deeltjes("druppel", Vector2(74, 268), 2 * _hard, 8.0 + 5.0 * _hard)
		await r.pauze(0.18)
		t += 0.18

func buiten(id: String, emmer_ := true) -> Node2D:
	var n := zet(id, WIE[id], BUITEN[id], 0 if BUITEN[id].x < 135.0 else 3)
	if emmer_ and EMMER.has(id): emmer(id, true, "k_emmer#boven", EMMER[id])
	elif id == "puntkomma" and emmer_: emmer(id, true, "k_emmertje#boven", Vector2(0, 2))
	return n

func _staat(id: String) -> Vector2: return r.figuur.position if id == "jij" else dier(id).position if dier(id) != null else BUITEN[id]
func _zet_met(id: String, plaat: String, houding: String) -> Node2D:
	var hier := _staat(id)
	var had := hoeden.has(id) and is_instance_valid(hoeden[id])
	var tex: Texture2D = hoeden[id].texture if had else null
	emmer(id, false)
	var n := zet(id, plaat, hier, 0 if hier.x < 135.0 else 3, houding)
	if n != null and had and tex != null and EMMER.has(id): emmer(id, true, "k_emmer#boven", EMMER[id])
	return n

## Achteruit naar de deur, en dan met zijn rug ertegenaan. `waar` = ergens anders dan zijn eigen plek.
func erheen(id: String, achteruit := true, waar := Vector2.INF) -> void:
	if r.gestopt: return
	var naar: Vector2 = waar if waar != Vector2.INF else TEGEN[id]
	if id == "jij":
		await ga("speler", naar, achteruit)
		return
	if dier(id) == null: buiten(id)
	await ga(id, naar, achteruit)
	if r.gestopt or dier(id) == null: return
	r.hoor("bonk", -8.0)
	r.wereld.beef(Vector2(0, 1), 0.12)
	_zet_met(id, DUWT[id], "duwt")

## Hij duwt achter de lichte stenen, met zijn rug tegen niets.
func niets(id: String) -> void:
	if r.gestopt or id == "jij" or dier(id) == null: return
	_zet_met(id, DUWT[id], "duwt")

func terug(id: String, achteruit := false) -> void:
	if r.gestopt: return
	if id == "jij":
		await ga("speler", BUITEN["jij"])
		return
	if dier(id) == null: return
	_zet_met(id, WIE[id], "")
	await ga(id, BUITEN[id], achteruit)

## Een rij lichte stenen dwars over de kade: hier beginnen de laatste tien stappen.
class Stenen extends Node2D:
	func _init() -> void: z_index = 1
	func _draw() -> void:
		for i in 10:
			var x := -6.0 + i * 29.0
			draw_rect(Rect2(x, 328, 27, 9), Color("b9a58c", 0.9))
			draw_rect(Rect2(x, 327, 27, 8), Color("fff8e4"))
			draw_rect(Rect2(x + 2, 333, 23, 2), Color("e9dcc0"))
