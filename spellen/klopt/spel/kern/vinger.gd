# SPDX-License-Identifier: GPL-3.0-or-later
class_name Vinger
extends RefCounted
## Een vinger tegelijk, welke dan ook: een iPhone telt zijn vingers anders dan een Android, en een muis heeft er geen. De namaakmuis die Godot bij een vinger maakt telt niet mee.
##   match _vinger.wat(e): "neer" ... "sleep" ... "op" ...
const GEEN := -999
const MUIS := -1
static var doof_tot := 0                 ## ms: tot dan telt een nieuwe tik niet. Gaat een ballon net weg, dan was die tik voor de ballon, en niet voor wat eronder ligt
static func doof(ms := 600) -> void: doof_tot = Time.get_ticks_msec() + (0 if Hoofd.rust else ms)
var _nr := GEEN
var _ms := 0
func wat(e: InputEvent) -> String:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return ""
	var nu := Time.get_ticks_msec()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT: return ""
		var nr: int = e.index if e is InputEventScreenTouch else MUIS
		if e.pressed:
			if nu < doof_tot: return ""
			if _nr != GEEN and nr != _nr and nu - _ms < 700: return ""      # er ligt al een vinger; ligt die al even stil, dan is zijn einde zoekgeraakt
			_nr = nr
			_ms = nu
			return "neer"
		if nr != _nr: return ""
		_nr = GEEN
		return "op"
	if e is InputEventScreenDrag and e.index == _nr or e is InputEventMouseMotion and _nr == MUIS:
		_ms = nu
		return "sleep"
	return ""
