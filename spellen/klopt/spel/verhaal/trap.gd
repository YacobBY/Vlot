# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De torentrap met Luiaard dwars eroverheen, in hoofdstukje 1, 3 en 4. Hij hangt (die houding heeft zijn eigen knipper, praat en slaap).
const WAAR := Vector2(142, 199)          ## hier ligt zijn buik op de tree, in kunstpixels
const BIJ := Vector2(206, 214)           ## hier kan Haak bij hem komen
static func zet(r: Regie) -> void:
	r.echt.toon("gat", false)
	r.echt.zet_dier("luiaard", "luiaard", r.px(WAAR.x, WAAR.y), 0, "hangt_slaapt")
	var d: Node2D = r.echt.dier("luiaard")
	d.zet_schaduw(false)
	d.diep = 130.0
	d.zet_neer(d.voxel)
	r.vak("torendeur", Rect2(194, 236, 44, 68))
static func oog(r: Regie, open: bool) -> void:             ## een oog gaat open: dat duurt even
	if not r.op_plek() or r.echt.dier("luiaard") == null: return
	await r.pauze(0.7)
	r.houding("luiaard", "hangt_knipper" if open else "hangt_slaapt")
	await r.pauze(1.0 if open else 0.2)
	if open: r.houding("luiaard", "hangt")
	await r.pauze(0.4)
static func zwaai(r: Regie) -> void:
	for i in 24:
		if not r.op_plek(): return
		r.echt.dier("luiaard").lijf().rotation = sin(i * 0.5) * 0.04
		await r.pauze(0.05)
	if r.op_plek(): r.echt.dier("luiaard").lijf().rotation = 0.0
