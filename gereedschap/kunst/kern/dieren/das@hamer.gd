# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@kamer.gd"
## DAS MET DE HAMER (Los, zomer): wat de kamer was is nu een hamer. Hij houdt hem rechtop naast zich, los van zijn jas en zijn oor. `slaat` en `muur` (A en B): tik, en hij zit erin.
## anker.slag = het midden van het slagvlak (in B: daar zit de kop van de spijker).
const IJZER := Color("#5E6684")
const IJZER_L := Color("#C3CBE0")
const HOUD := Vector3(2.4, 8.4, 10.8)

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["slaatA"]["arm"] = [Vector3(1.6, 15.0, 10.4), Vector3(3.4, 2.4, -7.0)]
	g["eigen"]["slaatB"]["arm"] = [Vector3(3.0, 12.0, 10.4), Vector3(3.4, 2.4, -7.0)]
	return g

func model() -> void:
	if not p["lig"] and not p.has("arm"):                     # zijn andere poot doet wat hij bij Das altijd doet
		var ver := Vector3(3.2, 1.8, -6.8)
		var poot := int(p.get("poot", 0))
		if poot == 1: ver = Vector3(10.6, 8.8, -6.2)
		elif poot > 1: ver = Vector3(2.8, 13.0, -12.0) if poot == 2 else Vector3(4.2, 13.6, -9.8)
		elif int(p["oog"]) == 4: ver = Vector3(5.2, 11.2, -7.0)
		elif p["mond"] == 3: ver = Vector3(6.6, 7.0, -6.6)
		elif p["mond"] == 1: ver = Vector3(4.4, 9.0 + p["hy"] * 0.4, -7.6)
		p = p.duplicate()
		p["arm"] = [HOUD, ver]
	super()

func _vast(h: Vector3, w: Vector3) -> void:
	_T = Transform3D.IDENTITY
	# steel schuin naar buiten, slagvlak naar buiten (bij de klap: naar beneden): zo staan ze van voren en van achteren haaks op elkaar, en blijft het een hamer
	var streek := int(p.get("streek", 0))
	w = [Vector3(-0.05, 1.0, 0.60), Vector3(-0.25, 1.0, 0.45), Vector3(0.05, 0.50, 1.0), Vector3(-0.10, 1.0, 0.60), Vector3(0.30, 1.0, 0.05)][streek].normalized()
	_staf(h - w * 3.4, h + w * 9.6, 1.00, 0.92, Color("#DDA25A"), "steel")
	var m := h + w * 10.2
	var langs: Vector3 = [Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)][streek]      # tegen de muur: naar voren
	langs = (langs - w * w.dot(langs)).normalized()
	_T = Transform3D(Basis(w, langs, w.cross(langs)), m)
	_staf(Vector3(0, -1.4, 0), Vector3(0, 1.6, 0), 1.75, 1.75, IJZER, "kop_hamer")
	_bus(Vector3(0, 3.4, 0), 1.1, 2.3, 2.5, IJZER_L, "slag", 0.25)
	_staf(Vector3(0, -1.6, 0), Vector3(-1.5, -5.2, 0), 1.5, 0.55, IJZER, "kop_hamer")
	_wijs("slag", Vector3(0, 4.6, 0))
	for q: Vector3 in [Vector3(4, 6, 0), Vector3(4, -7, 0), Vector3(-4, 6, 0)]: _ruim.append(_T * q)
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_punt.erase("raam")
	super(img, z, o, spiegel)
