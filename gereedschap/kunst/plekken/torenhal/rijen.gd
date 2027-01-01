# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de torenhal: elke rij loopt van vol licht naar diepe schaduw. De muur is warm, de sneeuw en het licht van buiten zijn koel; daartussen hangt de staart.
const STEEN: Array = [Color("#FFF2D8"), Color("#FAE2C0"), Color("#F0CFAC"), Color("#E0BA9C"), Color("#CAA290"), Color("#AF8A85"), Color("#917179"), Color("#73596A"), Color("#574459"), Color("#3F3347"), Color("#2D2638")]
const KOEL: Array = [Color("#F6F8FF"), Color("#E6E9F7"), Color("#D5D6EA"), Color("#C0BFD9"), Color("#A8A5C4"), Color("#8E8AAE"), Color("#757197"), Color("#5D5A7E"), Color("#484564"), Color("#35334C"), Color("#272638")]
const VLOER: Array = [Color("#FFF6E4"), Color("#EFE4DC"), Color("#DDD1D2"), Color("#C7BBC4"), Color("#AEA3B3"), Color("#948A9F"), Color("#7A718A"), Color("#615A74"), Color("#4A455D"), Color("#363347"), Color("#272534")]
const GLOED: Array = [Color("#FFEFC0"), Color("#FFDFA2"), Color("#F7C988"), Color("#E3AE78"), Color("#C79270"), Color("#A8796C"), Color("#876368"), Color("#694F60"), Color("#4F3F55"), Color("#393144"), Color("#292534")]
const SNEEUW: Array = [Color("#FFFFFF"), Color("#F6FAFF"), Color("#E8F0FB"), Color("#D5E2F3"), Color("#BDCEE7"), Color("#A2B5D5"), Color("#8699BE"), Color("#6A7BA3"), Color("#526086"), Color("#3D4868"), Color("#2C344D")]
const HOUT: Array = [Color("#FFE0A8"), Color("#F0C288"), Color("#DBA36D"), Color("#C08659"), Color("#A16D4C"), Color("#825645"), Color("#66443F"), Color("#4E3539"), Color("#3A2A33"), Color("#2B222D"), Color("#211C26")]
const IJZER: Array = [Color("#D5D8E6"), Color("#B3B7CD"), Color("#9397B3"), Color("#777B97"), Color("#5F627F"), Color("#4B4D69"), Color("#3B3C55"), Color("#2D2E43"), Color("#222335"), Color("#1D1D2C")]
const BRONS: Array = [Color("#FFF3C4"), Color("#FBDB90"), Color("#EAB968"), Color("#CD9753"), Color("#AB784A"), Color("#885D45"), Color("#684843"), Color("#4D3840"), Color("#382C39"), Color("#28222F")]
const TOUW: Array = [Color("#FFF6D8"), Color("#F8E5B8"), Color("#E8CB96"), Color("#D0AF7C"), Color("#B2926A"), Color("#92755D"), Color("#735B51"), Color("#564547"), Color("#3F343C"), Color("#2E2831")]
## De staart is van het beest (kern/dieren/beest.gd): blauwgrijs haar, een lichte pluim, en een gele strik.
const HAAR: Array = [Color("#EEF4FB"), Color("#DCE6F3"), Color("#C6D4E8"), Color("#AFC0DB"), Color("#99ADCC"), Color("#8499BC"), Color("#7085AB"), Color("#5D7096"), Color("#4B5B7D"), Color("#3C4966"), Color("#303A52")]
const STRIK: Array = [Color("#FFF2BE"), Color("#FFE08C"), Color("#F9CD62"), Color("#F0BE4A"), Color("#DBA440"), Color("#BD8639"), Color("#9B6A37"), Color("#785135"), Color("#593D33"), Color("#40302E")]
const ROOD: Array = [Color("#FFCDB8"), Color("#F9A58F"), Color("#EE8272"), Color("#DC6359"), Color("#C04E4F"), Color("#9F4049"), Color("#7E3743"), Color("#5E2F3C"), Color("#442835"), Color("#33222C")]
const WIT: Array = [Color("#FFFFFF"), Color("#FFF9EC"), Color("#F6EADB"), Color("#E5D5CB"), Color("#CDBBBB"), Color("#AFA0A9"), Color("#8E8294"), Color("#6C647B"), Color("#504B60"), Color("#3A3748")]
const VLAM := [Color("#FFFBE6"), Color("#FFF0B4"), Color("#FFD98A"), Color("#FFB85E"), Color("#F28F4C")]
