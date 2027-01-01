# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de bibliotheek, het klaslokaal en het theater (overgenomen uit plekken/loketten/rijen.gd, met een paar rijen erbij onderaan). Elke rij loopt in tien trappen van vol licht (roomgeel) naar de donkerste hoek (paarsblauw); het licht kiest de trap.
## GOUD, KOPER, ROOD, HOUT, BLAUW, IJZER en GROEN komen uit Baab (beeld1/rijen.gd, plekken/werkplaats/rijen.gd en plekken/leeszaal/rijen.gd; zelfde eigenaar), de rest is van hier.

const WAND: Array = [Color("#F6F4DC"), Color("#E5E9CD"), Color("#CDD9BB"), Color("#B2C5AB"), Color("#97AF9D"), Color("#7D9790"), Color("#667E82"), Color("#526573"), Color("#424F62"), Color("#343D50")]      ## de geverfde wand: deftig groen
const MARMER: Array = [Color("#FFFCF0"), Color("#FBF3E2"), Color("#F2E6D4"), Color("#E5D6C8"), Color("#D3C2BC"), Color("#BBABB0"), Color("#A093A4"), Color("#847B95"), Color("#6A6482"), Color("#534F6C")]
const TEGEL: Array = [Color("#FFF6E0"), Color("#F8E9D0"), Color("#EEDABF"), Color("#DFC8B0"), Color("#CBB2A3"), Color("#B39A97"), Color("#97828A"), Color("#7B6C7C"), Color("#62576B"), Color("#4C4558")]      ## de lichte tegels
const TEGELD: Array = [Color("#F0EED2"), Color("#DEE2C6"), Color("#C9D3B8"), Color("#B1C0AB"), Color("#98AA9E"), Color("#809392"), Color("#6A7C84"), Color("#566674"), Color("#455163"), Color("#363F50")]      ## de groene tegels
const PETROL: Array = [Color("#DDF1EC"), Color("#B3DAD6"), Color("#86BDBE"), Color("#5F9EA5"), Color("#47828D"), Color("#3A6A78"), Color("#325665"), Color("#2B4554"), Color("#253644"), Color("#1F2935")]
const NOOT: Array = [Color("#F6DDB4"), Color("#E6BF90"), Color("#CD9E72"), Color("#B2805D"), Color("#94674E"), Color("#785143"), Color("#5F403B"), Color("#4A3134"), Color("#39272E"), Color("#2B1F28")]
const HOUT: Array = [Color("#FFF0CC"), Color("#F6DCAE"), Color("#E6C28F"), Color("#D2A775"), Color("#B98B62"), Color("#9C7156"), Color("#7F5A4E"), Color("#654847"), Color("#4F3A41"), Color("#3C2E39")]
const PAPIER: Array = [Color("#FFFDF2"), Color("#FCF6E4"), Color("#F5EBD6"), Color("#E9DCC8"), Color("#D8C8BA"), Color("#C0AFAC"), Color("#A3949C"), Color("#857990"), Color("#6A607A"), Color("#524B62")]      ## borden, briefjes, formulieren
const GOUD: Array = [Color("#FFFDE8"), Color("#FFF2AE"), Color("#FFDB66"), Color("#F3B947"), Color("#D4943F"), Color("#AF733F"), Color("#885943"), Color("#674545"), Color("#4F3745"), Color("#3C2C3D")]
const KOPER: Array = [Color("#FFF3D8"), Color("#FFD6A6"), Color("#F9B47C"), Color("#E89262"), Color("#CD7351"), Color("#AB594C"), Color("#884848"), Color("#683A43"), Color("#4F2F3C"), Color("#3C2634")]
const ROOD: Array = [Color("#FFE0D2"), Color("#FCB9A6"), Color("#F3907F"), Color("#E16E67"), Color("#C5555B"), Color("#A34655"), Color("#813B4F"), Color("#633247"), Color("#4B2A3D"), Color("#382332")]
const KAFT: Array = [Color("#FBEFD2"), Color("#F0DDB4"), Color("#E1C795"), Color("#CDAD7A"), Color("#B59166"), Color("#987658"), Color("#7A5D4E"), Color("#5F4845"), Color("#48373C"), Color("#352A33")]
const GROEN: Array = [Color("#EFF5AC"), Color("#D3E892"), Color("#B0D784"), Color("#8CC27A"), Color("#6CA975"), Color("#558F73"), Color("#477671"), Color("#3E606B"), Color("#374C60"), Color("#303B52")]
const BLAUW: Array = [Color("#EEF7FD"), Color("#CFE6F7"), Color("#A3CCEC"), Color("#77ACDC"), Color("#568CC6"), Color("#4471AC"), Color("#3A5B8E"), Color("#324872"), Color("#2B385A"), Color("#252B46")]
const LILA: Array = [Color("#F6EEFB"), Color("#DFD2F0"), Color("#C3B1E0"), Color("#A590CB"), Color("#8975B2"), Color("#716096"), Color("#5B4E7B"), Color("#493F63"), Color("#39324E"), Color("#2B273C")]
const IJZER: Array = [Color("#C6C1D6"), Color("#A6A0BD"), Color("#8883A5"), Color("#6E6A8C"), Color("#5A5776"), Color("#494764"), Color("#3D3C55"), Color("#333249"), Color("#2A293E"), Color("#232233")]
const POT: Array = [Color("#FFE3BC"), Color("#FCC79B"), Color("#F2A981"), Color("#E08D70"), Color("#C77566"), Color("#AA6262"), Color("#8B535E"), Color("#6E4759"), Color("#563D51"), Color("#433146")]
const PRUIM: Array = [Color("#F6E0CC"), Color("#E3C2B0"), Color("#C9A295"), Color("#AC847F"), Color("#8E6A6E"), Color("#73555F"), Color("#5C4453"), Color("#483547"), Color("#37293A"), Color("#291F2D")]      ## de achterkant van de planken in het magazijn
# --- buiten (de Rechtstraat en de Sluiskade)
const GRAS: Array = [Color("#F4F3B2"), Color("#DEE796"), Color("#C3D884"), Color("#A5C57C"), Color("#88AF77"), Color("#6D9775"), Color("#587F74"), Color("#48686E"), Color("#3C5264"), Color("#333F55")]
const STOEP: Array = [Color("#FFF6E2"), Color("#FAEAD4"), Color("#F0DBC6"), Color("#E2C9BA"), Color("#CFB4B0"), Color("#B69DA7"), Color("#9A869D"), Color("#7E7090"), Color("#645C7E"), Color("#4F4B69")]      ## lichte stenen in laag licht
const KLINKER: Array = [Color("#F4D9C6"), Color("#E5C1B0"), Color("#D2A89E"), Color("#BA8F90"), Color("#A07984"), Color("#866678"), Color("#6D556C"), Color("#57465F"), Color("#433951"), Color("#332D43")]      ## de rijweg
const BAKSTEEN: Array = [Color("#FFD9BC"), Color("#F8BE9E"), Color("#EAA085"), Color("#D58473"), Color("#BA6C67"), Color("#9B5A60"), Color("#7C4A59"), Color("#613D51"), Color("#4B3148"), Color("#38283D")]
const ROZE: Array = [Color("#FFEFE4"), Color("#FCDACD"), Color("#F4C0B8"), Color("#E6A5A6"), Color("#D08C97"), Color("#B5768A"), Color("#96627C"), Color("#78506C"), Color("#5D415B"), Color("#46334A")]
const ZANDSTEEN: Array = [Color("#FFF8DE"), Color("#FDEBC2"), Color("#F5D9A8"), Color("#E7C393"), Color("#D0AA84"), Color("#B5917A"), Color("#967974"), Color("#786370"), Color("#5E4F65"), Color("#483E56")]
const ZWART: Array = [Color("#B3A9B2"), Color("#8E8594"), Color("#70687B"), Color("#595266"), Color("#484256"), Color("#3B3649"), Color("#312C3E"), Color("#282434"), Color("#211D2B"), Color("#1A1723")]      ## geteerd hout: bijna zwart, met een lila glans
const KANAAL: Array = [Color("#F4F8E6"), Color("#D3E8D9"), Color("#A8D0CB"), Color("#7DB2B8"), Color("#5B94A3"), Color("#46778C"), Color("#395F76"), Color("#304C62"), Color("#283B4E"), Color("#202D3D")]      ## het water bij de sluis
const MUUR: Array = [Color("#FDF1DE"), Color("#EFDFCF"), Color("#DBC9C0"), Color("#C3B0B0"), Color("#A896A1"), Color("#8D7D91"), Color("#736780"), Color("#5B526E"), Color("#47415B"), Color("#363247")]      ## grote grijze stenen
# --- erbij voor deze drie
const SCHORS: Array = [Color("#F8E0B8"), Color("#EAC795"), Color("#D4A878"), Color("#BA8B63"), Color("#9C7054"), Color("#7E5849"), Color("#634541"), Color("#4D3539"), Color("#3B2931"), Color("#2C2029")]      ## levend hout
const RING: Array = [Color("#FFF1D2"), Color("#FBE2BA"), Color("#F1CFA2"), Color("#E0B88C"), Color("#CA9E79"), Color("#AF846B"), Color("#906A60"), Color("#715256"), Color("#563F4B"), Color("#402F40")]      ## de vloer van jaarringen
const BERK: Array = [Color("#FFFEF6"), Color("#FBF6E8"), Color("#F1E9DA"), Color("#E2D8CC"), Color("#CCC0BA"), Color("#B0A3A6"), Color("#918591"), Color("#73687B"), Color("#585064"), Color("#423B4E")]
const GINGER: Array = [Color("#FFEBC4"), Color("#FFD59A"), Color("#FAB974"), Color("#EC9C5C"), Color("#D27F50"), Color("#AF664C"), Color("#8B504A"), Color("#6B3E46"), Color("#502F3E"), Color("#3B2434")]
const BLAD: Array = [Color("#F4F8B4"), Color("#DCEB97"), Color("#BBD986"), Color("#97C47B"), Color("#76AC75"), Color("#5D9273"), Color("#4C7871"), Color("#40616A"), Color("#374B5D"), Color("#2F394E")]
