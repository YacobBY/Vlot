# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de drukzolder: elke rij loopt in tien trappen van vol daglicht naar de donkerste hoek onder het dak.

const PLANK: Array = [Color("#FFF3DA"), Color("#F3DDBD"), Color("#E0C39E"), Color("#C9A582"), Color("#AE896C"), Color("#92705D"), Color("#775A51"), Color("#5F4847"), Color("#4A393E"), Color("#392D35")]
const BALK: Array = [Color("#F8E0B8"), Color("#DDBB92"), Color("#BC9571"), Color("#9A765C"), Color("#7D5E4F"), Color("#654B46"), Color("#523D40"), Color("#42323A"), Color("#352933"), Color("#2A212C")]
const KRANT: Array = [Color("#FFFCEE"), Color("#FBF0D8"), Color("#EEDFC4"), Color("#DBC8AE"), Color("#C2AD99"), Color("#A69287"), Color("#897878"), Color("#6E6069"), Color("#564B58"), Color("#423A48")]
const OUD: Array = [Color("#FFF2C8"), Color("#F8E0AC"), Color("#E9CA92"), Color("#D3AF7C"), Color("#B8936B"), Color("#9A785D"), Color("#7D6054"), Color("#644C4B"), Color("#4E3C42"), Color("#3C2F38")]      ## vergeelde kranten
const INKT: Array = [Color("#E4E6EE"), Color("#B9C0D2"), Color("#929CB6"), Color("#727E9C"), Color("#5A6684"), Color("#48536F"), Color("#3B455F"), Color("#30394F"), Color("#272E41"), Color("#1F2535")]
const MESSING: Array = [Color("#FFF6D0"), Color("#FFE199"), Color("#F0C26B"), Color("#D5A052"), Color("#B38046"), Color("#90643F"), Color("#714D3A"), Color("#573B34"), Color("#432D2D"), Color("#332326")]
const ROOD: Array = [Color("#FFDCC8"), Color("#F9AF98"), Color("#E98472"), Color("#CF6059"), Color("#AF4A50"), Color("#8E3C49"), Color("#703242"), Color("#562A3A"), Color("#422331"), Color("#321C28")]
const WIT: Array = [Color("#FFFFFA"), Color("#F6F4EE"), Color("#E6E3E2"), Color("#CFCCD2"), Color("#B2B0BE"), Color("#9492A6"), Color("#77768E"), Color("#5E5D76"), Color("#48485F"), Color("#37374B")]
const TOUW: Array = [Color("#FFF0CC"), Color("#F0D9AC"), Color("#DABC8C"), Color("#BE9C71"), Color("#9F7F5E"), Color("#826651"), Color("#675048"), Color("#513F40"), Color("#3F3237"), Color("#31272E")]
const GROEN: Array = [Color("#F0F6D0"), Color("#C6E0B4"), Color("#96C49E"), Color("#6CA48A"), Color("#518678"), Color("#426C68"), Color("#375757"), Color("#2E4648"), Color("#26373B"), Color("#1F2B30")]
