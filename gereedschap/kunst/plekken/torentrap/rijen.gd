# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de toren van binnen: elke rij loopt in tien trappen van vol licht naar diepe schaduw. In het licht goud, in de schaduw paars.
const STEEN: Array = [Color("#FFDDB0"), Color("#F0BE97"), Color("#DBA284"), Color("#C08A79"), Color("#A37570"), Color("#866267"), Color("#6B505D"), Color("#534053"), Color("#3E3247"), Color("#2D263A")]
const VOEG: Array = [Color("#FFF0CE"), Color("#F8D9B4"), Color("#E6BF9F"), Color("#CCA590"), Color("#AF8C83"), Color("#917576"), Color("#755F6A"), Color("#5B4B5D"), Color("#45394F"), Color("#322A3F")]
const KALK: Array = [Color("#FFF7DE"), Color("#FBE7C6"), Color("#F0D3B2"), Color("#DCBAA0"), Color("#C2A192"), Color("#A48885"), Color("#866F78"), Color("#69586A"), Color("#504358"), Color("#3B3247")]
const HOUT: Array = [Color("#FFEDBE"), Color("#F9D499"), Color("#E8B67A"), Color("#CD9762"), Color("#AD7A54"), Color("#8C614B"), Color("#6D4B46"), Color("#523A40"), Color("#3B2C38"), Color("#2A212E")]
const VLOER: Array = [Color("#FFF3D4"), Color("#EEDDC2"), Color("#D8C5B3"), Color("#BEABA5"), Color("#A19097"), Color("#857888"), Color("#6A6076"), Color("#514A63"), Color("#3B374F"), Color("#2A283C")]
const IJZER: Array = [Color("#D5D8E6"), Color("#B3B7CD"), Color("#9397B3"), Color("#777B97"), Color("#5F627F"), Color("#4B4D69"), Color("#3B3C55"), Color("#2D2E43"), Color("#222335"), Color("#1A1A29")]
const BRONS: Array = [Color("#FFF0B8"), Color("#FAD686"), Color("#E6B462"), Color("#C8924F"), Color("#A57347"), Color("#835A44"), Color("#644642"), Color("#4A363F"), Color("#352A37"), Color("#251F2D")]
const TOUW: Array = [Color("#FFF4D0"), Color("#F6E0AE"), Color("#E3C48C"), Color("#C8A673"), Color("#A98862"), Color("#896C57"), Color("#6A534D"), Color("#4F3F44"), Color("#39303A"), Color("#29242E")]
const LICHT := [Color("#FFFBE6"), Color("#FFF3C8"), Color("#FFE8A8"), Color("#FFD98A")]
