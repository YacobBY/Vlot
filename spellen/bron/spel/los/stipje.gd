# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stipje
extends RefCounted
## Het maatje dat meeloopt. De wereld (geleend van Baab) vraagt ernaar met deze naam; hier is dat Enzo, de vleermuis.
const PLAAT := "vleermuis"
static var bordje_om := false
static func nu() -> String: return PLAAT
