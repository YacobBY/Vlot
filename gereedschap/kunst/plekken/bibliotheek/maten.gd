# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de bibliotheek in de boom. De stam is rond en wordt uitgerekend: een punt op de wand heeft een hoek (0 = recht achter, -90 links, 90 rechts) en een hoogte boven de
## vloer, in stammaten; proj() geeft de pixel. De kijker staat op D voor het midden van de stam, met zijn oog op hoogte H, en dat is rij OY van het beeld. De rekenwijze komt van plekken/torenhal.

const BOVEN := 120
const OX := 132.0
const OY := 118.0
const D := 300.0
const H := 162.0
const R := 150.0                    ## de straal van de stam
const NUL := Vector2i(135, 224)

const GAANDERIJ := 232.0            ## de vloer van de gaanderij
const RG := 122.0                   ## tot hier steekt hij uit
const KIER := [-59.0, -25.0]        ## daar is hij open: er staat de trap
const TRAP := Vector2(-90, 75)      ## het midden van de wenteltrap: opzij, en naar achteren
const TREDEN := 18
const TRAPR := 34.0

const RAAM := Vector2(213, 25)      ## het ronde raam, hoog in de stam
const DEUR := [95, 176, 121]        ## de deur naar buiten: links, top, rechts
const LESSENAAR := Vector2i(147, 262)
const STOEL := Vector2i(231, 297)
const STRONK := Vector2i(181, 281)
const LUIK := [205, 150, 241, 189]
const KAT := Vector2i(35, 325)
const BORD := [90, 88, 196, 130]
const GEHEIM := [167, 197, 197, 224]

static func graden(r: float) -> float: return rad_to_deg(r)

## Per kolom van het beeld: de hoek op de wand (graden), hoe groot een maat daar is, en hoe ver langs de wand.
static func kolom(px: float, r := R) -> Vector3:
	var u := (px - OX) / D
	var z := (-u * u * D + sqrt(maxf(0.0, r * r * (1.0 + u * u) - u * u * D * D))) / (1.0 + u * u)
	var a := atan2(u * (z + D), z)
	return Vector3(rad_to_deg(a), D / (D + z), a * r)

static func wereld(x: float, z: float, y: float) -> Vector2:
	var s := D / (D + z)
	return Vector2(OX + x * s, OY - (y - H) * s)

static func proj(a: float, r: float, y: float) -> Vector2: return wereld(r * sin(deg_to_rad(a)), r * cos(deg_to_rad(a)), y)

static func rij(s: float, y: float) -> float: return OY - (y - H) * s

## De rij waar de vloer begint.
static func vloerrij(x: float) -> float: return OY + H * kolom(x + 0.5).y
