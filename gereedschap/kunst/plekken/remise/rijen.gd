# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/torentrap/rijen.gd"
## De kleuren van de remise, naast die van de toren. Elke rij loopt in tien trappen van lamplicht naar diepe nacht.
const GEELLAK: Array = [Color("#FFF8C4"), Color("#FFE88E"), Color("#FBD15E"), Color("#EAB04A"), Color("#CB8D43"), Color("#A56D41"), Color("#80523F"), Color("#5D3F3F"), Color("#42303A"), Color("#2D2331")]
const ROOM: Array = [Color("#FFFDEC"), Color("#FFF3D2"), Color("#F7E0B8"), Color("#E3C6A2"), Color("#C6A892"), Color("#A38A86"), Color("#80707C"), Color("#605870"), Color("#47435F"), Color("#33314C")]
const DOFGEEL: Array = [Color("#F0DFAE"), Color("#DEC48C"), Color("#C9A874"), Color("#AF8C66"), Color("#93735C"), Color("#775D56"), Color("#5E4B50"), Color("#483B48"), Color("#352D3D"), Color("#262132")]
const DOFROOM: Array = [Color("#E9DEC8"), Color("#D5C7B3"), Color("#BDAEA1"), Color("#A29492"), Color("#877C84"), Color("#6D6576"), Color("#565168"), Color("#423F57"), Color("#312F46"), Color("#242337")]
const DAK: Array = [Color("#F7B79A"), Color("#DF8F78"), Color("#C07065"), Color("#9F5A5B"), Color("#804A54"), Color("#663E4D"), Color("#503445"), Color("#3E2A3C"), Color("#2E2133"), Color("#21192A")]
const KEI: Array = [Color("#F3E2C8"), Color("#DAC5B0"), Color("#BEA99F"), Color("#A08E91"), Color("#837683"), Color("#696074"), Color("#534D65"), Color("#403D55"), Color("#302F45"), Color("#232336")]
const PETROL: Array = [Color("#BFE3DA"), Color("#8EC6C0"), Color("#63A5A6"), Color("#47868E"), Color("#376B78"), Color("#2F5565"), Color("#294353"), Color("#223443"), Color("#1B2735"), Color("#141C28")]
const MAANLICHT := Color("#A9B6E6")
