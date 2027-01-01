# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de zomerstoep, elke rij van zon naar schaduw. In de zon warm, in de schaduw lila.
const MINT: Array = [Color("#F4FBF2"), Color("#DFF3E6"), Color("#C9E8D9"), Color("#AFD8C9"), Color("#92C2B6"), Color("#76A6A1"), Color("#5E8889"), Color("#4A6B71")]
const GEEL: Array = [Color("#FFFCEC"), Color("#FFF4D4"), Color("#FDE8BA"), Color("#F4D79F"), Color("#E2BE88"), Color("#C69F78"), Color("#A48070"), Color("#806466")]
const BAKSTEEN: Array = [Color("#FBDCC6"), Color("#F3C3A8"), Color("#E9AA90"), Color("#DA927E"), Color("#C27B6E"), Color("#A26565"), Color("#82525B"), Color("#634150")]
const WIT: Array = [Color("#FFFFFF"), Color("#FFFAEF"), Color("#F6EDE0"), Color("#E6D9D3"), Color("#CFC0C4"), Color("#B1A3B0"), Color("#8F8497"), Color("#6D667C")]
const PANBLAUW: Array = [Color("#D2E5F6"), Color("#B3D0EC"), Color("#94B8DF"), Color("#779ECC"), Color("#5F85B5"), Color("#4C6C98"), Color("#3C557B"), Color("#304261")]
const PANROOD: Array = [Color("#FACBB2"), Color("#F2AC95"), Color("#E6907E"), Color("#D27669"), Color("#B65E5C"), Color("#944C52"), Color("#723E49"), Color("#553240")]
const GLAS: Array = [Color("#F0F9FD"), Color("#D4EBF8"), Color("#B3D9F1"), Color("#91C4E6"), Color("#74ABD5"), Color("#5B8EBB"), Color("#48719A")]
const BINNEN: Array = [Color("#D9B896"), Color("#B9967F"), Color("#977A74"), Color("#78626C"), Color("#5E4E60"), Color("#4A3F51"), Color("#3A3344")]
const TEGEL: Array = [Color("#FFF9EC"), Color("#F8EEE0"), Color("#EDE0D3"), Color("#DECFC6"), Color("#CABAB7"), Color("#AF9FA4"), Color("#90838F"), Color("#70677A"), Color("#554E62")]
const KLINKER: Array = [Color("#F6D2BC"), Color("#E8B8A2"), Color("#D69E8C"), Color("#BE857A"), Color("#A16D6B"), Color("#82595F"), Color("#654856")]
const HOUT: Array = [Color("#FFE6B8"), Color("#F3CB96"), Color("#E0AE78"), Color("#C69060"), Color("#A77551"), Color("#875D48"), Color("#694841"), Color("#4F383A")]
const ROZE: Array = [Color("#FFF0F0"), Color("#FFDCE0"), Color("#FAC2CC"), Color("#EFA3B3"), Color("#DB859A"), Color("#BC6A82"), Color("#98546E"), Color("#744259")]
const ROOD: Array = [Color("#FFD2BC"), Color("#FAAC93"), Color("#EF8A76"), Color("#DD6B5E"), Color("#C25552"), Color("#A0454B"), Color("#7D3843"), Color("#5E2E3B")]
## GOUD 1 blijft bij Palet.LICHT vandaan: een goudgeel dat precies op een lamp lijkt, brandt in de avond.
const GOUD: Array = [Color("#FFF8D6"), Color("#FDEDBE"), Color("#FDDA7C"), Color("#F3C25A"), Color("#DBA24C"), Color("#BB8346"), Color("#956744"), Color("#704E40")]
const BLAUW: Array = [Color("#DCEFFB"), Color("#BADCF4"), Color("#94C3E8"), Color("#72A7D6"), Color("#588BBE"), Color("#46709E"), Color("#38587E"), Color("#2D4460")]
const GROEN: Array = [Color("#E4F2AC"), Color("#C8E494"), Color("#A9D283"), Color("#8ABD78"), Color("#6DA470"), Color("#558A69"), Color("#437062"), Color("#355856")]
const IJZER: Array = [Color("#E4E6F0"), Color("#C6C9DA"), Color("#A5A9C0"), Color("#868AA5"), Color("#6A6E8B"), Color("#525571"), Color("#3F415A"), Color("#2F3146")]
## Punt (kern/gasten, egel@punt): bruine stekels, een licht gezicht, en zijn sjaal.
const STEKEL: Array = [Color("#C1A894"), Color("#A4826A"), Color("#8A6552"), Color("#725146"), Color("#5B4139"), Color("#46332F")]
const ORANJE: Array = [Color("#F0966A"), Color("#DE7A50"), Color("#D26E49"), Color("#B85C40"), Color("#98493A"), Color("#743A34")]
const SJAALWIT: Array = [Color("#FBFFFA"), Color("#E6F6EC"), Color("#CDE8DB"), Color("#AFCFC6"), Color("#8EADA9"), Color("#6E8A8B")]
