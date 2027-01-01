# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL MET EEN PAN OP ZIJN KOP (Hup, verhaal 1: het regent, hij wil een pet, en Eend brengt een pan). Dezelfde slak; zijn steeltjes komen eronderuit, aan allebei de kanten.
## Alleen wat hij er in het verhaal mee doet; voor de rest is er krul.gd.
const PAN := Color("#A3B2C1")
const PAN_L := Color("#E6EDF2")
const STEEL := Color("#5A4A4E")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "loopA", "loopM", "loopB", "hupjeA", "hupjeM", "hupjeB", "zit"]

func _init(pak_ := "") -> void:
	super(pak_)
	steelvoet = Vector3(1.2, 1.0, 2.6)
	steelmaat = Vector2(2.8, 0.70)

func houdingen() -> Array: return HEEFT

## Omgekeerd, een beetje scheef. De steel wijst altijd opzij: daaraan zie je dat het een pan is, en geen pet.
func _op_kop(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-0.3, 4.6, 0), -0.10, 0.0, 0.10)
	_bus(Vector3(0, 0, 0), 0.5, 4.9, 4.9, PAN_L, "panrand", 0.4)
	_bus(Vector3(0, 2.4, 0), 2.2, 4.5, 4.2, PAN, "pan", 0.7)
	_bus(Vector3(0, 4.5, 0), 0.35, 3.3, 3.2, PAN_L, "bodem", 0.3)
	var m := _T * Vector3(0, 2.6, 0)
	_T = Transform3D.IDENTITY
	var w := (Vector3(1.0, 0.30, -0.80) if not achter else Vector3(-0.9, 0.34, -0.5)).normalized()
	_staf(m + w * 4.2, m + w * 10.4, 0.80, 1.10, STEEL, "pansteel")
	_ruim.append(m + w * 13.0)
