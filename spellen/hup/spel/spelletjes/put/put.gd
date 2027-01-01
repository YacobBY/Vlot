# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/veld.gd"
## De put. Je roept iets, en hij roept het terug: langzaam en laag, zoals Krul het zou zeggen. Roep je hard, dan komt er een kikker kijken wie dat was.
## Zonder microfoon roepen de dieren: tik er een aan en het roept in de put. Haas praat zo vlug dat niemand hem verstaat, tot de put het langzaam nazegt.
## Het geluid van een kind: de pagina houdt het alleen in het geheugen, speelt het een keer terug en gooit het dan weg. Hier komt alleen binnen hoe hard het is. Er wordt niets bewaard en niets verstuurd.
const WIE := [                      # wie, waar (deel van breed en hoog), hoe groot, zijn roep: [map, naam, toon]
	{"wie": "geit", "x": 0.14, "y": 0.615, "m": 2.0, "k": 0, "roep": ["geluid", "mee", 0.0]},
	{"wie": "haas", "x": 0.88, "y": 0.60, "m": 2.0, "k": 3, "roep": ["geluid", "ratel", 0.0]},
	{"wie": "eend", "x": 0.13, "y": 0.80, "m": 2.0, "k": 0, "roep": ["spel", "kwaak_1", 0.0]},
	{"wie": "kat", "x": 0.87, "y": 0.80, "m": 2.0, "k": 3, "roep": ["spel", "miauw", 0.0]},
	{"wie": "haan", "x": 0.76, "y": 0.965, "m": 2.0, "k": 3, "roep": ["spel", "haan_kraait", 0.0], "hard": true},
	{"wie": "krul", "x": 0.27, "y": 0.965, "m": 2.0, "k": 0, "roep": ["woord", "hup", 0.0]}]
const TRAAG := 0.6                  ## zo langzaam, en dus zo laag, roept de put
const HARD := 0.26                  ## vanaf hier komt de kikker; of als het twee keer zo hard is als wat er eerder geroepen werd (een telefoon trekt het volume zelf recht)
const GEDULD := 4                   ## en na zoveel keer roepen komt hij toch: iedereen mag hem zien

var f := 2.667
var fa := 1.778
var bezig := false
var wiebel := 0.0
var kikker := 0.0                   ## zo lang is hij er nog
var ringen: Array[Dictionary] = []  ## geluid dat de put in gaat of eruit komt: {"t", "duur", "van", "naar", "groot"}
var wie_roept := -1
var roept_t := 0.0
var luistert := false               ## de microfoon is open
var hoe_hard := 0.0                 ## wat er nu binnenkomt, 0 tot 1
var mic := "dicht"                  ## dicht, vraagt, open, nee
var _peil := 0.0
var _mond := 0.0
var _beurt := 0
var _pieken: Array[float] = []      ## hoe hard er eerder geroepen werd
var _zonder_kikker := 0
var _straks := -1                   ## wie er hierna roept
var echo: Array[Dictionary] = []        ## wat er de put in gaat en er groot en langzaam weer uit komt, om te zien: {t, duur, van, naar, wie, uit}. wie -1 = de mond van het kind
var _deed_voor := false             ## de eerste keer doet Krul het vrij vlug voor
var _sprong: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

func begin() -> void:
	Geluid.sfeer("water")
	stem.haal_vast(["res://spelletjes/geluid/mee.ogg", "res://spelletjes/geluid/ratel.ogg", "res://spelletjes/geluid/put.ogg"])
	await wacht(0.5)
	stem.zin("put_roep")
	_sprong[5] = 1.0

func leg() -> void:
	f = heel(8.0 / 3.0 if size.x < 470.0 else 3.2)
	fa = heel(maxf(size.x / 270.0, size.y / 360.0), 1)

func put_plek() -> Vector2: return Vector2(size.x * 0.5, size.y * 0.735)
func gat() -> Vector2: return put_plek() + Vector2(-2, -34) * f
func put_vak() -> Rect2: return Rect2(put_plek() + Vector2(-41, -81) * f, Vector2(84, 96) * f)
func knop() -> Rect2: return Rect2(put_plek() + Vector2(-27, -2) * f * 0.5 + Vector2(0, 8), Vector2(66, 66))
func plek(i: int) -> Vector2: return Vector2(size.x * WIE[i]["x"], size.y * WIE[i]["y"])
func maat(i: int) -> float: return heel(minf(WIE[i]["m"], size.x / 190.0))
func vak(i: int) -> Rect2:
	var p := Beeld.dier(WIE[i]["wie"], "rust", WIE[i]["k"])
	return Rect2(plek(i) + p.schuif * maat(i), p.maat() * maat(i)).grow(4.0)

# ------------------------------------------------------------------ de vinger

func neer(p: Vector2) -> void:
	if knop().grow(6.0).has_point(p):
		_mic_tik()
		return
	for i in [5, 4, 3, 2, 1, 0]:
		if vak(i).has_point(p):
			_dier_roept(i)
			return
	if put_vak().has_point(p):
		wiebel = 1.0
		Geluid.speel("druppel", -4.0)
		if not luistert and not bezig: _mic_tik()
	else:
		spetter(p, 5, Color("abd48c"), 70.0)
		Geluid.speel("ritsel", -10.0)

func _klinkt(r: Array, toon: float, db: float) -> float:
	match r[0]:
		"geluid": return stem.geluid(r[1], toon, db)
		"woord": return stem.woord(r[1], toon, db)
	return stem.klink("res://geluid/%s.ogg" % r[1], Stem.halve(toon), db)

func _dier_roept(i: int) -> void:
	if bezig:                                         # de put is nog bezig: dit dier wipt vast, en roept zo
		_sprong[i] = 0.7
		_straks = i
		Geluid.speel("plop", -14.0)
		return
	bezig = true
	_straks = -1
	_mic_stil(true)
	wie_roept = i
	_sprong[i] = 1.0
	var r: Array = WIE[i]["roep"]
	var s := _klinkt(r, 0.0, 0.0)
	roept_t = s
	_ring(plek(i) - Vector2(0, 40.0 * maat(i)), gat(), 0.5, 1.0)
	_echo(i, false)
	await wacht(s + 0.25)
	wie_roept = -1
	await _slik(WIE[i].has("hard"))
	# de put roept het terug: langzaam, laag, en met een galm die uitsterft
	var laag := 12.0 * log(TRAAG) / log(2.0)
	var duurt := _klinkt(r, laag, 0.0)
	_mond = duurt
	_echo(i, true)
	for k in 3:
		_ring(gat(), gat() - Vector2(0, 150.0), 1.1, 1.6 + k * 0.5)
		await wacht(0.22)
		_klinkt(r, laag - 0.15 * k, -8.0 - 6.0 * k)
	await wacht(maxf(0.1, duurt - 0.66))
	if WIE[i].has("hard"): await _kikker()
	bezig = false
	stil = 0.0
	if _straks >= 0: _dier_roept(_straks)
	else: _mic_stil(false)

## Het geluid valt erin.
func _slik(hard := false) -> void:
	wiebel = 1.0
	stem.geluid("put", 0.0, -3.0)
	if hard: spetter(gat(), 12)
	await wacht(0.45)

func _kikker() -> void:
	kikker = 2.6
	spetter(gat(), 14)
	Geluid.speel("plons", -8.0)
	await wacht(0.5)
	Geluid.speel("kwaak", -2.0)
	await wacht(stem.zin("put_kikker") * 0.5)
	await wacht(1.0)
	Geluid.speel("plonsje", -6.0)

## Zo zie je de echo, ook zonder geluid: wie roept vliegt klein de put in, en komt er groot en langzaam weer uit.
func _echo(wie: int, uit: bool) -> void:
	var van := gat() if uit else plek(wie) - Vector2(0, 30.0 * maat(wie)) if wie >= 0 else Vector2(size.x * 0.5, size.y + 20.0)
	echo.append({"t": 0.0, "duur": 1.9 if uit else 0.55, "van": van, "naar": gat() - Vector2(0, 74.0 * f) if uit else gat(), "wie": wie, "uit": uit})

func _teken_echo(e: Dictionary) -> void:
	var g: float = e["t"] / e["duur"]
	var h := 1.0 - pow(1.0 - g, 2.0) if e["uit"] else g * g
	var p: Vector2 = (e["van"] as Vector2).lerp(e["naar"], h) + Vector2(sin(t * 4.0) * 5.0 * f * g if e["uit"] else 0.0, 0.0 if e["uit"] else -sin(g * PI) * 26.0 * f)
	var s := heel(f * (lerpf(0.5, 1.5, h) if e["uit"] else lerpf(0.9, 0.35, h)))
	var kl := Color(0.86, 0.94, 1.0, 0.8 * minf(1.0, (1.0 - g) * 3.0)) if e["uit"] else Color.WHITE
	var om := fmod(t, 0.5 if e["uit"] else 0.24) < (0.25 if e["uit"] else 0.12)
	if e["wie"] >= 0:
		var w: Dictionary = WIE[e["wie"]]
		var q := Beeld.dier(w["wie"], "praatA" if om else "praatB", w["k"])
		zet(q, p + Vector2(0, q.vak.size.y * 0.4 * s), s, 0.0, Vector2(1.0 + 0.07 * sin(t * 7.0), 1.0 - 0.07 * sin(t * 7.0)) if e["uit"] else Vector2.ONE, kl)
	else: _mondje(p, s * 1.1, om, kl)

func _mondje(p: Vector2, s: float, open_: bool, kl := Color.WHITE) -> void:
	var m := Vector2(Mondje.B, Mondje.H) * s
	draw_texture_rect(Mondje.plaat("aa", 3 if open_ else 1), Rect2(heel_punt(p - m * 0.5), m), false, kl)

func _ring(van: Vector2, naar: Vector2, duur: float, groot: float) -> void: ringen.append({"t": 0.0, "duur": duur, "van": van, "naar": naar, "groot": groot})

# ------------------------------------------------------------------ de microfoon (alleen in de browser)

## Alles gebeurt in de pagina: opnemen in het geheugen zolang er geroepen wordt, een keer terugspelen (trager en lager, met een galm), en dan is het weg.
## window.HupPut: open(), dicht(), stil(ja), stand() -> "mic|hard|toestand|piek" met toestand luistert, hoort, klaar, speelt.
const JS := """
(function () {
  if (window.HupPut) return;
  var ctx, stroom, bron, knoop, stil = false, mic = 'dicht', staat = 'luistert', hard = 0, piek = 0, stukken = [], voor = [], rust = 0, lang = 0, vloer = 0.005, speelt = null;
  function weg() { stukken = []; voor = []; lang = 0; rust = 0; }
  function stuk(e) {
    var x = e.inputBuffer.getChannelData(0), som = 0, i;
    for (i = 0; i < x.length; i++) som += x[i] * x[i];
    var r = Math.sqrt(som / x.length), s = x.length / ctx.sampleRate; hard = Math.max(r * 4, hard * 0.7);
    if (stil || staat === 'klaar' || staat === 'speelt') { weg(); return; }
    var kopie = new Float32Array(x);
    if (staat === 'luistert') {
      voor.push(kopie); if (voor.length > 3) voor.shift();                 // een stukje van net ervoor, anders is de eerste letter weg
      if (r < Math.max(0.02, vloer * 3)) vloer = vloer * 0.97 + r * 0.03;      // hoe rumoerig het hier is: wat daar maar net boven komt is geen roep
      else { staat = 'hoort'; stukken = voor; voor = []; lang = 0; rust = 0; piek = r; }
      return;
    }
    stukken.push(kopie); lang += s; piek = Math.max(piek, r); rust = r < Math.max(0.014, vloer * 2) ? rust + s : 0;
    if (rust > 0.45 || lang > 3.5) staat = lang - rust > 0.12 ? 'klaar' : 'luistert';
    if (staat === 'luistert') weg();
  }
  window.HupPut = {
    open: function () {
      if (mic === 'open' || mic === 'vraagt') return;
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) { mic = 'nee'; return; }
      mic = 'vraagt';
      if (navigator.audioSession) navigator.audioSession.type = 'play-and-record';
      var C = window.AudioContext || window.webkitAudioContext; ctx = ctx || new C(); ctx.resume();
      navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: false, autoGainControl: true } }).then(function (s) {
        if (mic !== 'vraagt') { s.getTracks().forEach(function (t) { t.stop(); }); return; }
        stroom = s; bron = ctx.createMediaStreamSource(s); knoop = ctx.createScriptProcessor(2048, 1, 1); knoop.onaudioprocess = stuk;
        bron.connect(knoop); var nul = ctx.createGain(); nul.gain.value = 0; knoop.connect(nul); nul.connect(ctx.destination);
        weg(); staat = 'luistert'; mic = 'open';
      }, function () { mic = 'nee'; if (navigator.audioSession) navigator.audioSession.type = 'playback'; });
    },
    /** Roep het terug: een keer, en dan is het weg. Geeft hoeveel tellen het duurt. */
    roep: function (traag) {
      if (staat !== 'klaar' || !stukken.length) { staat = 'luistert'; return 0; }
      var n = stukken.reduce(function (a, q) { return a + q.length; }, 0), b = ctx.createBuffer(1, n, ctx.sampleRate), d = b.getChannelData(0), o = 0, top = 0.01, i;
      stukken.forEach(function (q) { d.set(q, o); o += q.length; }); weg();
      for (i = 0; i < n; i++) top = Math.max(top, Math.abs(d[i]));
      var zacht = ctx.createGain(); zacht.gain.value = Math.min(6, 0.8 / top);
      var laag = ctx.createBiquadFilter(); laag.type = 'lowpass'; laag.frequency.value = 2400;
      var galm = ctx.createDelay(1), terug = ctx.createGain(), nat = ctx.createGain(); galm.delayTime.value = 0.24; terug.gain.value = 0.42; nat.gain.value = 0.5;
      speelt = ctx.createBufferSource(); speelt.buffer = b; speelt.playbackRate.value = traag; speelt.connect(zacht); zacht.connect(laag);
      laag.connect(ctx.destination); laag.connect(galm); galm.connect(terug); terug.connect(galm); galm.connect(nat); nat.connect(ctx.destination);
      staat = 'speelt'; var duurt = n / ctx.sampleRate / traag;
      speelt.onended = function () { speelt.buffer = null; speelt = null; b = null; d = null; setTimeout(function () { laag.disconnect(); nat.disconnect(); if (staat === 'speelt') staat = 'luistert'; }, 900); };
      speelt.start(); return duurt;
    },
    stil: function (ja) { stil = ja; if (ja) weg(); if (ja && staat === 'hoort') staat = 'luistert'; },
    dicht: function () {
      if (stroom) stroom.getTracks().forEach(function (t) { t.stop(); });
      if (knoop) { knoop.onaudioprocess = null; knoop.disconnect(); } if (bron) bron.disconnect();
      try { if (speelt) speelt.stop(); } catch (e) {}
      stroom = knoop = bron = null; weg(); mic = 'dicht'; staat = 'luistert'; hard = 0;
    },
    stand: function () { return mic + '|' + hard.toFixed(3) + '|' + staat + '|' + piek.toFixed(3); }
  };
  document.addEventListener('visibilitychange', function () { if (document.visibilityState === 'hidden') window.HupPut.dicht(); });
}());
"""
func _web() -> bool: return OS.has_feature("web")
func _js(wat: String) -> Variant: return JavaScriptBridge.eval(wat, true) if _web() else null

func _mic_tik() -> void:
	Geluid.speel("klik", -4.0)
	wiebel = 0.6
	if not _web():
		mic = "nee"
		_dier_roept(5)
		return
	if mic == "open":
		_js("HupPut.dicht()")
		mic = "dicht"
		luistert = false
		return
	_js(JS)
	_js("HupPut.open()")
	mic = "vraagt"

func _mic_stil(ja: bool) -> void: if mic == "open": _js("HupPut.stil(%s)" % ("true" if ja else "false"))

func _exit_tree() -> void: if _web() and mic != "dicht": _js("window.HupPut && HupPut.dicht()")

func _luister(dt: float) -> void:
	if mic in ["dicht", "nee"] or not _web(): return
	_peil += dt
	if _peil < 0.05: return
	_peil = 0.0
	var q := str(_js("HupPut.stand()")).split("|")
	if q.size() < 4: return
	if q[0] == "nee" and mic == "vraagt":                      # het mag niet, of het kan niet: dan doen de dieren het
		mic = "nee"
		_dier_roept(5)
		return
	if mic == "open" and q[0] == "dicht":                      # het scherm was even weg
		mic = "dicht"
		luistert = false
		return
	if q[0] == "open" and mic != "open":
		mic = "open"
		luistert = true
		Geluid.speel("plop", -8.0)
	hoe_hard = lerpf(hoe_hard, clampf(float(q[1]), 0.0, 1.0), 0.5)
	if q[2] == "hoort" and (echo.is_empty() or echo[-1]["t"] > 0.3): _echo(-1, false)
	if q[2] == "hoort" and randf() < 0.6: _ring(Vector2(size.x * 0.5, size.y + 10.0), gat(), 0.55, 0.8 + hoe_hard * 1.6)
	if q[2] == "klaar" and not bezig: _roep_terug(float(q[3]))

func _roep_terug(piek: float) -> void:
	bezig = true
	var eerder := 0.0
	for q in _pieken: eerder += q / _pieken.size()
	var hard := piek > HARD or not _pieken.is_empty() and piek > eerder * 2.0 or _zonder_kikker >= GEDULD - 1
	_pieken.append(piek)
	if _pieken.size() > 5: _pieken.pop_front()
	_zonder_kikker = 0 if hard else _zonder_kikker + 1
	await _slik(hard)
	var duurt := float(_js("HupPut.roep(%f)" % TRAAG))
	_mond = duurt
	_echo(-1, true)
	var over := duurt
	while over > 0.0:
		_ring(gat(), gat() - Vector2(0, 150.0), 1.1, 1.4 + piek * 3.0)
		await wacht(0.26)
		over -= 0.26
	await wacht(0.6)
	if hard: await _kikker()
	bezig = false
	stil = 0.0

# ------------------------------------------------------------------ elk beeld

func loop(dt: float) -> void:
	wiebel = maxf(0.0, wiebel - dt * 1.6)
	kikker = maxf(0.0, kikker - dt)
	_mond = maxf(0.0, _mond - dt)
	roept_t = maxf(0.0, roept_t - dt)
	for i in _sprong.size(): _sprong[i] = maxf(0.0, _sprong[i] - dt * 2.2)
	for e in echo: e["t"] += dt
	echo = echo.filter(func(e: Dictionary) -> bool: return e["t"] < e["duur"])
	for r in ringen: r["t"] += dt
	ringen = ringen.filter(func(r: Dictionary) -> bool: return r["t"] < r["duur"])
	_luister(dt)
	# blijft het stil, dan doet een dier het voor, met de hand erbij
	if stil > (7.0 if _deed_voor else 2.6) and not bezig and not luistert:
		stil = 0.0
		_deed_voor = true
		_hint()
	if luistert and not bezig and stil > 4.5:                  # de microfoon staat aan en er komt niets: Eend doet voor hoe je roept
		stil = 0.0
		_dier_roept(2)

func _hint() -> void:
	var i: int = [5, 2, 0, 3, 1][_beurt % 5]
	_beurt += 1
	hand_naar(vak(i).get_center())
	await wacht(0.8)
	if vinger >= 0 or bezig: return
	hand_tik()
	await wacht(0.3)
	hand_weg()
	_dier_roept(i)

func teken() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("abd48c"))
	var a := Beeld.achter("beekweg")
	if a != null: draw_texture_rect(a, Rect2(heel_punt(Vector2((size.x - 270.0 * fa) * 0.34, size.y - 360.0 * fa)), a.get_size() * fa), false)
	_teken_dier(0)
	_teken_dier(1)
	var p := put_plek()
	schaduw(p + Vector2(0, 12.0 * f), 74.0 * f, f)
	var d := sin(wiebel * PI * 4.0) * 0.03 * wiebel
	var beeld := "put#%d" % (2 if kikker > 0.35 and kikker < 2.35 else 1 if kikker > 0.0 else 0)
	zet(Beeld.plek("beekweg", beeld), p, f, d, Vector2(1.0 + 0.04 * sin(t * 18.0) * minf(1.0, _mond * 3.0), 1.0 - 0.04 * sin(t * 18.0) * minf(1.0, _mond * 3.0)))
	for r in ringen: _teken_ring(r)
	for e in echo: _teken_echo(e)
	for i in [2, 3, 4, 5]: _teken_dier(i)
	_teken_knop()

func _teken_dier(i: int) -> void:
	var w: Dictionary = WIE[i]
	var om := fmod(t, 0.26) < 0.13
	var h := "knipper" if fmod(t + i * 0.77, 3.6) < 0.12 else "rust"
	if wie_roept == i and roept_t > 0.0: h = {"haas": "ratelA" if om else "ratelB", "haan": "kraaitA" if om else "kraaitB"}.get(w["wie"], "praatA" if om else "praatB")
	elif kikker > 0.0: h = "blijA" if fmod(t, 0.4) < 0.2 else "blijB"
	elif _mond > 0.0 or wiebel > 0.0: h = "kijk"
	var q := plek(i)
	var m := maat(i)
	schaduw(q, 34.0 * m, m)
	zet(Beeld.dier(w["wie"], h, w["k"]), q - Vector2(0, sin(_sprong[i] * PI) * 20.0), m)

## Een ring van geluid: naar de put toe wordt hij kleiner, eruit wordt hij groter.
func _teken_ring(r: Dictionary) -> void:
	var g: float = r["t"] / r["duur"]
	var erin: bool = r["naar"] == gat()
	var m: Vector2 = r["van"].lerp(r["naar"], g)
	var b: float = (30.0 * (1.0 - g * 0.7) if erin else 16.0 + g * 46.0) * r["groot"]
	var kl := Color(1, 1, 1, (0.9 - 0.4 * g) if erin else (1.0 - g) * 0.95)
	var n := int(b * 0.5) + 10
	for i in n:
		var h := TAU * i / n
		draw_rect(Rect2(heel_punt(m + Vector2(cos(h) * b, sin(h) * b * 0.42)), Vector2.ONE * f * (1.0 if g > 0.6 and not erin else 1.5)), kl)

## De knop op de put: een microfoon. Staat hij aan, dan klopt hij mee met hoe hard het kind roept.
func _teken_knop() -> void:
	var k := knop()
	var open := mic == "open"
	if open:
		for j in 2:
			var r := 46.0 + j * 11.0 + hoe_hard * (30.0 + j * 26.0) + sin(t * 4.0 - j) * 2.5
			for i in 30: draw_rect(Rect2(heel_punt(k.get_center() + Vector2.from_angle(TAU * i / 30.0 + t * 0.3) * r - Vector2.ONE * f), Vector2.ONE * f * (2.0 - j * 0.6)), Color("fff6cc") if j == 0 else Color(1, 0.96, 0.8, 0.7))
	(_vak_aan if open else _vak).draw(get_canvas_item(), k)
	zet(Beeld.ding("knop/microfoon"), k.get_center() + Vector2(0, -2), heel(1.7), 0.0, Vector2.ONE, Color.WHITE if mic != "nee" else Color(1, 1, 1, 0.45))
	if open and not bezig:                                     # nu jij: een mond die opengaat, en wat eruit komt gaat de put in
		var om := fmod(t, 0.9) < 0.45
		_mondje(k.get_center() + Vector2(k.size.x * 0.5 + 34.0 * f, 0), f * (1.25 if om else 1.05), om)
		for j in 3:
			var g := fmod(t * 0.9 + j / 3.0, 1.0)
			draw_rect(Rect2(heel_punt((k.get_center() + Vector2(k.size.x * 0.5 + 34.0 * f, -12.0 * f)).lerp(gat(), g)), Vector2.ONE * f * 3.0), Color(1, 0.96, 0.8, 1.0 - g * 0.6))
var _vak_aan := PixelVak.maak(Stijl.GEEL, Stijl.RAND, Vector2(6, 6), 3)

func vlakken() -> Dictionary:
	var u := {"terug": huisje(), "mic": knop(), "put": Rect2(gat() - Vector2(30, 60), Vector2(60, 50))}
	for i in WIE.size(): u[WIE[i]["wie"]] = vak(i)
	return u
func stand() -> Dictionary: return {"bezig": bezig, "mic": mic, "hard": snappedf(hoe_hard, 0.01), "kikker": kikker > 0.0, "js": str(_js("window.HupPut ? HupPut.stand() : ''"))}
