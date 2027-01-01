# SPDX-License-Identifier: GPL-3.0-or-later
"""De rolverdeling: per figuur wie hij is, wat hij zegt (uit zijn eigen verhaal) en drie stemmen die ver uit elkaar liggen. Geen stem lijkt op een bestaand mens: het programma bedenkt ze uit de beschrijving.
stukken: [regie in het Engels, woorden, keer zo lang (mag weg)], of een getal = stilte. f0 = tussen welke toonhoogtes (Hz) de stem hoort te liggen. proef = de tekst waarmee de stem bedacht wordt (zo min mogelijk r na een klinker)."""
SPELLEN = {"hup": ["krul", "haas", "geit", "eend", "mier", "haan", "koe", "schaap"], "klopt": ["haak", "reiger", "bever", "luiaard", "nachtegaal", "hamster", "wolf", "specht"], "tenzij": ["puntkomma", "otter", "raaf", "uil"], "bron": ["enzo", "meeuw", "aanhaal", "zeehond", "huib", "siem"]}
R = {}
def rol(id, naam, hij, wie, uitleg, proef, gewoon, grappig, gevoel, *stemmen): R[id] = dict(naam=naam, hij=hij, wie=wie, uitleg=uitleg, proef=proef, zinnen=dict(gewoon=gewoon, grappig=grappig, gevoel=gevoel), stemmen=[dict(wat=w, stem=s, f0=f, **(o[0] if o else {})) for w, s, f, *o in stemmen])

# ---------- Hup ----------
rol("krul", "Krul", "He", "een slak met alle tijd van de wereld", "Hij stelt zich voor, krijgt een pen in plaats van een pet, en komt voor het eerst van zijn leven te vroeg.",
    [["very slow, quietly delighted", "Ik wil soep.", 1.5], .4, ["slow, savouring the word", "Das heeft soep.", 1.5], .5, ["slow, mildly surprised, calm", "Dat is... een poes.", 1.6], .4, ["slow and mild, just watching", "Nu drinkt de poes.", 1.5]],
    [["very slow and warm, as if he has all day", "Hoi.", 1.4], .6, ["a long calm breath before his own name, friendly, unhurried", "Ik ben... Krul.", 1.8]],
    [["slow, deadpan, looking at the wrong thing", "Een pen.", 1.5], .7, ["slow and mild, a plain observation while the rain drips off him", "Ik word nog steeds nat.", 1.5]],
    [["slow, deeply moved, he can hardly believe it", "Dat is mij...", 1.6], .5, ["quietly proud, glowing with wonder", "nog nooit gebeurd.", 1.6]],
    ("een oude, warme man die elk woord proeft", "An old man of about seventy with a deep, round, warm, breathy voice, playing a snail in an audio drama for very young children. Extremely slow and content, tasting every word, with long calm breaths and all the time in the world.", (70, 135)),
    ("een dromerig, licht stemmetje, zacht en lief", "A dreamy little boy's voice, light, soft and airy, performed by a young woman, playing a small snail in an audio drama for very young children. Very slow, sleepy and gentle, full of quiet wonder, always a tiny smile.", (190, 330)),
    ("droog en een beetje door zijn neus, hij kijkt nergens van op", "A droll man of about forty-five with a dry, nasal, lazy, drawling tenor voice, playing a snail in a comic audio play for young children. Very slow, deadpan, never surprised by anything, secretly very kind.", (110, 190)))
rol("haas", "Haas", "He", "een haas die te vlug praat", "Hij rent voorbij, en al zijn woorden zitten aan elkaar. Zo hoort het: het kind trekt zijn zinnen later open.",
    [["very fast, splashing past, cheerful", "Kom je mee?", .7], ["very fast, breathless", "Ik ga naar Das, en Das heeft soep!", .7], ["very fast, laughing at himself", "Ik was toch al nat!", .7], ["very fast, impatient, hopping", "Soep, soep, ik wil soep!", .7], ["very fast, already running", "Kom dan, kom dan, we gaan!", .7], ["very fast, over his shoulder", "Ik ben al weg!", .7]],
    [["very fast, splashing past, curious", "Kun je wel zwemmen?", .72], ["fast, bursting with pride, he has a present", "Ik heb een boot voor je!", .72]],
    [["extremely fast, ears up", "Soep?", .9], ["extremely fast, words run together, already running off", "Ik ben al weg!", .72]],
    [["very fast, sudden alarm", "Te zwaar!", .8], ["very fast, panicking, words tumbling over each other", "Er moet er één uit!", .72], ["very fast, cheerful again in one second", "Ik was toch al nat!", .72]],
    ("jong, licht en buiten adem", "A young man in his twenties with a light, bright, boyish tenor voice, playing a hare in a cartoon for very young children. Talks far too fast, breathless, bouncing with energy, always already on his way.", (170, 290)),
    ("een hoog piepstemmetje dat over zijn woorden struikelt", "A high, squeaky, excitable cartoon voice performed by a woman, playing a little hare in an animated series for very young children. Chatters at top speed, giggly and jumpy, words tumbling over each other.", (250, 430)),
    ("schor en gejaagd, als een koopman die te laat is", "A hurried man of about fifty-five with a hoarse, raspy, crackling low voice, like a market seller who is late, playing a hare in a comic audio play for young children. Rattles at top speed, panting, big-hearted.", (80, 165)))
rol("geit", "Geit", "She", "een geit die alles opeet, en zo weinig mogelijk zegt", "Ze praat met volle mond: over een sok, over een stukje kukeleku, en over taart. (Die laatste zin is van Geit uit Klopt.)",
    [["chewing while she talks, brisk, no shame", "Ik heb het gedaan."], .3, ["mouth full of paper, content", "Zonde om weg te gooien."], .3, ["chewing, bored, explaining the obvious", "Ik wist even niets te zeggen."], .3, ["flattered, chewing", "Smal? Ik?"], .2, ["pleased, swallowing", "Dank je."]],
    [["chewing slowly, a flat satisfied hum with a full mouth", "Mmm.", 1.3], .4, ["dry, flat, mouth full, a little regretful", "Hij is bijna schoon.", 1.2]],
    [["chewing slowly, dry, like a food critic who is rather pleased", "Het smaakt naar ochtend.", 1.2]],
    [["simple and heartfelt, suddenly tender, as if that settles it", "Maar ik hou van taart.", 1.25]],
    ("laag en droog, met een volle mond", "A stout woman of about fifty-five with a low, flat, dry, slightly bleating voice, playing a goat in a comic audio play for young children. Always chewing while she talks, deadpan, completely unashamed.", (130, 205)),
    ("jong en brutaal, met een blaatje erin", "A bright young woman with a high, nasal voice and a quavering, bleating edge, playing a greedy goat in a cartoon for young children. Chewing, brisk, cheeky, always looking for the next snack.", (220, 360)),
    ("een oud, krakend vrouwtje dat rustig doorkauwt", "An old countrywoman of about eighty with a thin, cracked, creaky, quavering voice, playing a goat in an audio drama for young children. Chewing slowly, stubborn, unbothered, content.", (150, 260)))
rol("eend", "Eend", "She", "een eend die alles verkeerd verstaat, en er blij mee is", "Krul vraagt of dat een drup was. Zij hoort iets anders.",
    [["thrilled, proud", "Kijk! Een pen!"], .2, ["cheerful, honestly surprised", "Dat zei je toch?"], .2, ["cheerful and completely sure of herself", "Soep! Dat zei ik."], .2, ["eager, helpful, already diving", "Ik heb nog een idee!"], .2, ["blissful, splashing", "Zacht, zacht!"]],
    [["bright, loud and cheerful, waddling up", "Dag Krul!"], ["quick, curious, a bit quacky", "Waar ga je heen?"]],
    [["excited and hungry, hearing it all wrong", "Een rups?"], .2, ["looking around quickly, delighted", "Waar?", 1.1]],
    [["a gasp of pure delight", "Kijk!"], ["bursting with pride, as if this was the plan all along", "Ik heb een poes!", 1.1]],
    ("vrolijk en luid, met een kwaakje erin", "A cheerful woman of about thirty-five with a loud, bright, nasal, slightly quacking voice, playing a duck in a cartoon for very young children. Always delighted, always certain, always wrong.", (210, 360)),
    ("een blije oude tante die slecht hoort", "A jolly old lady of about seventy-five with a wobbly, fluting, old-fashioned voice, a bit hard of hearing, playing a duck in an audio drama for very young children. Warm, chirpy, quite sure she heard it right.", (170, 300)),
    ("zwaar, hees en hartelijk", "A big hearty woman of about fifty with a deep, husky, smoky, booming voice and a belly laugh, playing a duck in a comic audio play for very young children. Enthusiastic, generous, understands nothing.", (120, 200)))
rol("mier", "Mier", "She", "een mier: heel klein, en de baas", "Ze zit in het huisje van Krul, en denkt dat hij een bus is. Ze wil naar zee.",
    [["firm, final", "Dat is mijn riem."], .2, ["brisk, indignant", "Ik zwaai al de hele dag."], .2, ["sharp, disbelieving", "Een slak?"], .2, ["short and final", "Dat zeg ik niet."], .2, ["strict, reading out a rule", "Vol is vol."], .2, ["bossy, impatient", "Plak ze! Vandaag nog!"]],
    [["sharp, hands on hips, she has been waiting for days", "Eindelijk!"], .2, ["brisk, indignant, counting it out", "Ik zit hier al drie dagen."]],
    [["brisk, a complaint at the counter, not really a question", "Waarom rijdt deze bus zo langzaam?"]],
    [["whispering, thrilled, holding her breath", "Hoor je dat?", 1.1], .4, ["jubilant, the happiest she has ever been", "De zee!", 1.4]],
    ("een heel hoog, scherp stemmetje met een grote mond", "A tiny girl with a very high, thin, sharp little voice, playing an ant in a cartoon for very young children. Bossy, brisk, hands on her hips, enormous confidence in a very small body.", (270, 460)),
    ("een streng oud dametje, als een conductrice", "A strict little old lady of about seventy with a crisp, clipped, reedy voice, like a ticket inspector, playing an ant in an audio drama for young children. Precise, impatient, always in charge.", (170, 260)),
    ("verrassend laag en schor, als een sergeant", "A gruff woman of about forty-five with a surprisingly low, hoarse, gravelly voice, like a drill sergeant, playing a very small ant in a comic audio play for young children. Short orders, no nonsense, a soft heart.", (110, 185)))

# verhaal 3: het erf
rol("haan", "Haan", "He", "een deftige haan, en zijn lied zit vast", "Hij is hees: er komt geen kukeleku uit. Aan het eind kraait hij weer.",
    [["calm and dignified, announcing", "Dat is mijn lied."], .3, ["stately, a little offended", "Ik sta hier al de hele nacht."], .3, ["dignified, patient, close by", "Heel zacht. Stuk voor stuk."], .3, ["slow and proud", "Dat ben ik."], .2, ["solemn", "Nu echt."]],
    [["hoarse stage whisper, dignified, a little ashamed", "Dat was ik.", 1.1], .4, ["hoarse stage whisper, grave, as if announcing bad news about a relative", "Mijn lied zit vast.", 1.1]],
    [["hoarse stage whisper, listening carefully, surprised", "Het klopt.", 1.1], .3, ["hoarse stage whisper, offended, precise", "Maar het klinkt als een koe.", 1.1]],
    [["no longer whispering: clear, strong, solemn", "Nu echt.", 1.1], .3, ["clear and strong, a real invitation", "Kraai je mee?", 1.1], .3, ["a full, glorious rooster crow, loud and long", "Kukeleku!", 1.5]],
    ("een oude zanger die zijn stem kwijt is", "A proud, dignified man of about sixty with a warm, husky, slightly hoarse tenor voice, like an old opera singer who has lost his voice, playing a rooster in an audio drama for very young children. Formal, careful with every word, a little vain, secretly kind.", (105, 200)),
    ("jong en ijdel, met een scherp randje", "A vain young man of about twenty-eight with a bright, ringing, slightly sharp, nasal tenor voice, playing a rooster in a cartoon for very young children. Chest out, formal, very precise, easily offended.", (150, 270)),
    ("een krakend oud heertje, heel precies", "A stiff little old gentleman of about eighty with a thin, scratchy, creaking, rather high voice, playing a rooster in an audio play for young children. Old-fashioned manners, every syllable exact, deeply serious.", (140, 250)))
rol("koe", "Koe", "She", "een koe die graag wil helpen", "Ze vindt een stuk van het lied van Haan, en het zegt bijna haar naam.",
    [["low and slow, kind", "Goeiemiddag."], .3, ["slow, touched", "Het zegt bijna mijn naam."], .3, ["slow, pleased to be of use", "Ik heb iets gevonden."], .3, ["slow and brave", "Ik doe het wel."], .3, ["slow, half yawning", "Ik slaap nog niet."]],
    [["low, slow and kind, pleased to be of use", "Goeiemorgen.", 1.25], .3, ["low, slow, proud of it", "Ik heb iets gevonden.", 1.15]],
    [["low, slow, pleased, counting", "Kuku.", 1.3], .3, ["low, slow, sincerely flattered", "Dat ben ik twee keer.", 1.15]],
    [["low, slow, hopeful, a little shy", "Mag ik het ook eens doen?", 1.2]],
    ("laag, rond en heel vriendelijk", "A large, kind woman of about fifty with a low, round, warm, slow alto voice, playing a cow in an audio drama for very young children. Unhurried, helpful, a little sleepy, every vowel long and soft.", (125, 205)),
    ("jong en dromerig, met een brede glimlach", "A gentle young woman of about twenty-five with a full, dreamy, slightly dopey, mid-range voice, playing a cow in a cartoon for very young children. Slow, trusting, always pleased, a wide smile.", (165, 260)),
    ("heel diep, ze loeit bijna", "A very big woman of about sixty with an exceptionally deep, broad, husky contralto voice, almost a moo, playing a cow in a comic audio play for young children. Heavy, slow, good-natured, unbothered by anything.", (95, 165)))
rol("schaap", "Schaap", "She", "een schaap dat alles goed vindt", "Er zit een stuk van het lied in haar wol. Ze rekt elke e uit.",
    [["soft and content", "Ik vind hem mooi."], .3, ["soft, mildly surprised", "Ben ik dat?"], .3, ["soft, pleased", "Hij begint met mij."], .3, ["content, knitting while she talks", "Mij is alles goed."], .3, ["soft, relieved", "Dat kietelde al."]],
    [["soft and woolly, mildly surprised, the e stretched into a bleat", "Bèèèn ik dat?", 1.5], .3, ["soft, content, relieved", "Dat kriebelde al.", 1.1]],
    [["soft, the first e stretched into a bleat, satisfied", "Mèèèt mij vooraan.", 1.4], .3, ["soft, satisfied", "Mooi.", 1.2]],
    [["soft and woolly, looking up at the sun", "Ik vind hem mooi.", 1.2], .3, ["soft, quietly proud", "Hij begint met mij.", 1.15]],
    ("zacht en wollig, met een trilling", "A soft-spoken woman of about forty-five with a woolly, gentle, quavering, slightly bleating voice, playing a sheep in an audio drama for very young children. Content with everything, slow, cosy, knitting while she talks.", (175, 285)),
    ("een beverig omaatje", "A tiny old grandmother of about eighty with a high, shaky, bleating, tremulous voice, playing a sheep in an audio play for young children. Sweet, slow, pleased with everything and everyone.", (190, 320)),
    ("jong en loom, ze vindt alles best", "A relaxed girl of about eighteen with a light, airy, lazy, slightly nasal voice, playing a sheep in a cartoon for very young children. Drawling, drowsy, perfectly content.", (195, 320)))

# ---------- Klopt ----------
rol("haak", "Haak", "He", "een ekster die alles tussen haakjes zegt: zachtjes, opzij, wantrouwig", "Hij stelt zich voor, ziet Geit het bewijs opeten, en probeert een getuige wakker te houden.",
    [["very dry, very quiet, under his breath", "Niemand vroeg iets."], .3, ["reluctantly impressed, a muttered aside", "Hij bekent iets wat hij nog moet gaan doen."], .3, ["conspiratorial, inviting, close to the microphone", "Een gat kun je uitknippen."], .3, ["hushed and fascinated", "Wit."], .2, ["low, suspicious", "Hij zegt iets niet."]],
    [["a confiding aside, hushed, close to the microphone", "Ik ben Haak."], .2, ["dry, muttered behind his wing", "Ik zeg alles tussen haakjes."], .5, ["a little smug, almost a whisper", "Dan heb ik het nooit gezegd."]],
    [["muttered, suddenly alert", "Bewijs."], .2, ["under his breath, hardly believing it", "Ze heeft bewijs."], .3, ["very dry, quiet delight", "En ze kauwt erop."]],
    [["urgent whisper, leaning in", "Wie dan?"], .4, ["whisper, getting worried", "Hé."], ["hissing, louder", "Hé!"], ["losing his patience, the whisper breaks into his real voice", "Niet gaan slapen!"]],
    ("laag en droog, een oude speurder die mompelt", "A man of about fifty-five with a low, dry, gravelly voice, always speaking under his breath, playing a suspicious magpie detective in an audio play for children. Muttered asides close to the microphone, sceptical, deadpan.", (75, 135)),
    ("jong en scherp, hij sist je iets toe", "A sly young man in his twenties with a light, sharp, quick, whispery tenor voice, playing a magpie in an audio drama for children. Hushed, hurried secrets from the corner of his mouth, crisp consonants, nosy.", (130, 240)),
    ("oud en krakend, hij moppert zachtjes", "An old man of about eighty with a thin, croaky, rattling, high voice, like a creaking door, playing a magpie in a comic audio play for children. Half whispered grumbling, distrustful of everyone, secretly fond of you.", (120, 230)))
rol("reiger", "Burgemeester Reiger", "He", "de deftige burgemeester, die alles ontkent", "Hij ontkent voor iemand iets vraagt. En aan het eind vertelt hij het toch, steeds zachter.",
    [["stiff, dignified, looking past you", "Ik heb het aan niemand gezegd."], .3, ["formal, a little too quick", "Die wet is van mij."], .3, ["offended, chin up", "Dat is zo, en dat blijft zo."], .3, ["stately, closing the subject", "Ik wens u een goede dag."], .3, ["stiff, touched", "Dank je."]],
    [["formal and stately, every word polished", "Een burgemeester houdt zich aan de wet.", 1.1]],
    [["loud, stiff and offended, before anyone has asked anything", "Ik was het niet!"], .2, ["offended bark, a little too fast", "Die sok niet!"], .2, ["indignant, rising", "De fontein niet!"]],
    [["his dignity melting, smaller and quieter", "Dus deed ik het 's nachts.", 1.1], .5, ["ashamed, almost whispered", "Op mijn sokken.", 1.2]],
    ("diep en statig, elk woord gepoetst", "A stately gentleman of about sixty with a deep, resonant, plummy baritone voice, playing a heron who is a mayor in a comic audio play for children. Pompous, slow, full of offended dignity, every word polished.", (75, 140)),
    ("hoog, bekakt en snel beledigd", "A thin, elderly aristocrat of about seventy-five with a high, reedy, nasal, trembling voice, playing a heron who is a mayor in an audio drama for children. Easily insulted, stiff, upper class, full of indignation.", (150, 270)),
    ("glad en beleefd, en net te snel met zijn antwoord", "A smooth politician of about forty with a polished, velvety, light tenor voice, playing a heron who is a mayor in an audio play for children. Charming, too quick to deny everything, nervous underneath his good manners.", (115, 185)))
rol("bever", "Bever", "She", "een uitvinder die in stappen praat", "Ze bekent omdat er taart is. En dan geeft ze toe dat ze alleen geoefend heeft.",
    [["brisk, orderly", "Stap één: jij zwijgt."], .2, ["practical", "Stap twee: ik bouw."], .2, ["proud", "Stap drie: het beweegt."], .4, ["measuring it by eye, precise", "Stap één: te lang."], .2, ["precise, dry", "Stap twee: veel te lang."]],
    [["clipped and orderly, confessing", "Stap één: ik heb het gedaan."], .2, ["same rhythm, businesslike", "Stap twee: jij schrijft dat op."], .2, ["a small proud pause before the last word, greedy", "Stap drie: taart."]],
    [["firm correction, hopeful, she wants it badly", "Stap vier: een klein stukje.", 1.1]],
    [["small and stiff, the orderliness holding her together", "Stap één: ik ben niet geweest.", 1.1], .4, ["recovering a little pride, vulnerable", "Stap twee: ik heb wel geoefend.", 1.1]],
    ("helder en kordaat, een vrouw met een plan", "A practical woman of about forty with a clear, firm, mid-range voice, playing a beaver who is an inventor in an audio play for children. Clipped and orderly, every step the same length, brisk, proud of her plan.", (165, 245)),
    ("warm en hees, iemand met een werkplaats", "A hearty older woman of about sixty-five with a low, warm, husky, smoky voice, playing a beaver with a workshop in an audio drama for children. Sturdy, unhurried, counting on her fingers, a chuckle in her voice.", (115, 180)),
    ("jong en precies, een slimmerik die te snel telt", "A very young, geeky woman with a high, quick, precise, slightly nasal voice, playing a beaver who invents machines in a cartoon for children. Eager, exact, speeding up when she is proud.", (240, 380)))
rol("luiaard", "Luiaard", "He", "een eerlijke getuige, die altijd bij vorige week begint", "Hij hangt al dagen op de trap. Als hij eindelijk boven is, heeft iemand anders het al gedaan.",
    [["extremely slow, dreamy, content", "Mooi geluid.", 1.7], .6, ["extremely slow, mild and completely sincere", "Ik had mijn ogen dicht.", 1.7], .6, ["very slow and willing", "Dat doe ik wel.", 1.7]],
    [["extremely slow and warm, half asleep", "Hallo.", 1.7], .7, ["very slow, quietly proud, no hurry", "Ik ben bijna boven.", 1.6]],
    [["very slow, thinking back", "Vannacht.", 1.6], .5, ["very slow, friendly", "Ja.", 1.5], .5, ["very slow, settling in for a long story", "Dat begon vorige week dinsdag.", 1.5]],
    [["one small, surprised, disappointed syllable", "O.", 1.5], .8, ["slow, a little sad, no bitterness", "Het is al gedaan.", 1.7]],
    ("heel diep, en bijna in slaap", "A very large, sleepy man with an extremely deep, soft, rumbling bass voice, playing a sloth in an audio drama for children. Endlessly slow, warm, half asleep, long pauses, completely honest.", (55, 105)),
    ("jong en zweverig, met lange klinkers", "A mellow, dreamy young man with a soft, hazy, light tenor voice, playing a sloth in a cartoon for children. Drawling, floating, stretching his vowels, a peaceful smile, no hurry ever.", (125, 215)),
    ("een vriendelijke opa die steeds moet gapen", "A friendly old man of about eighty with a thin, hoarse, creaky, yawning voice, playing a sloth in an audio drama for children. Very slow, polite, stops to breathe in the middle of everything.", (95, 180)))
rol("nachtegaal", "Nachtegaal", "He", "de stadsdichter, die op rijm getuigt", "Hij begint zijn verklaring, draait eromheen, en schaamt zich voor het woord dat niet rijmt.",
    [["soft, lilting, almost sung", "Het is nacht."], .3, ["lilting, savouring the picture", "De maan schijnt op het dak."], .3, ["musical, pleased with the sound", "Ik zing een lied, en niemand slaapt."], .4, ["light and polite", "Zo mooi is het."], .2, ["wistful", "Zo stil."]],
    [["reciting his own verse, lilting, four clear beats", "Ik zing bij nacht, dat is mijn vak,", 1.1], .2, ["reciting, the rhyme lands lightly", "ik zit daarvoor op ieders dak.", 1.1]],
    [["airy, as if he did not hear it well", "Wie het was?"], .4, ["evasive, already looking at another roof", "Dat rijmt nergens op.", 1.1]],
    [["soft and ashamed, almost sung", "Het was een sok.", 1.1], .4, ["falling phrase, tender", "Maar een sok is van iemand.", 1.1], .4, ["very soft, a confession", "Een doek is van iedereen.", 1.1]],
    ("helder en licht, hij zingt bijna", "A graceful young man with a clear, silvery, musical, high tenor voice, playing a nightingale who is a poet in an audio play for children. Lilting, almost singing, light as air, polite and evasive.", (150, 270)),
    ("een oude toneelspeler die van zijn eigen verzen geniet", "A grand old stage actor of about seventy with a rich, rolling, deep, velvety voice, playing a nightingale who is the town poet in a comic audio play for children. Reciting with relish, dramatic pauses, in love with his own verses.", (75, 140)),
    ("zacht en hees, een nachtstem dicht bij je oor", "A shy, melancholy man of about thirty with a soft, breathy, husky voice, half whispering, playing a nightingale who writes poems at night in an audio drama for children. Tender, wistful, very close to the microphone.", (95, 165)))

# zaak 2: wie denkt te weten wat er onder het zeil staat
rol("hamster", "Bakker Hamster", "She", "een bakker met haar wangen vol", "Zij weet het zeker: onder het zeil staat een oven.",
    [["mouth full, brisk and practical", "Het is een oven, en die moet je aansteken."], .3, ["busy, certain", "Ik bak al de hele nacht."], .3, ["after a big swallow, unbothered", "Goed. Maar het had gekund."], .3, ["smug, cheeks full", "Zie je wel."]],
    [["busy and certain, cheeks full", "Daar ben je.", 1.1], .2, ["brisk, tapping the paper", "Het is een oven. Hier staat het.", 1.1]],
    [["smug, cheeks full", "Zie je wel. Je moest hem alleen aansteken.", 1.1]],
    [["after a big swallow, unbothered", "Goed. Ik rook mijn eigen brood.", 1.1], .4, ["a little stubborn", "Maar het had gekund.", 1.1]],
    ("rond en bedrijvig, met volle wangen", "A plump, busy woman of about forty-five with a warm, round, slightly muffled voice, playing a hamster who is a baker in an audio drama for children. Talks with her cheeks full, brisk, practical, never in doubt.", (165, 275)),
    ("klein, hoog en vlug", "A tiny, quick woman with a high, chirpy, bubbly voice, playing a hamster who is a baker in a cartoon for children. Cheeks full of crumbs, bossy, cheerful, always busy.", (240, 400)),
    ("laag en stevig, een echte bakkersvrouw", "A sturdy baker's wife of about sixty with a low, floury, husky voice, playing a hamster in a comic audio play for children. Plain words, mouth full, stubborn, kind-hearted.", (125, 210)))
rol("wolf", "Wolf", "He", "een kleermaker: groot, grijs, en heel vriendelijk", "Hij breit onder het praten. Hij hoort iets ratelen, en dat is hij zelf.",
    [["very soft and kind", "Het is een naaimachine, hoor."], .4, ["gentle, unhurried, knitting on", "Ik maak een sok, een hele lange."], .3, ["soft, mildly surprised at himself", "O. Dat ben ik zelf, hoor."], .3, ["kind", "Kijk maar."]],
    [["very soft and kind, knitting on", "Het is een naaimachine, hoor.", 1.15], .2, ["gentle", "Kijk maar.", 1.15]],
    [["soft, mildly surprised at his own needles", "O.", 1.2], .3, ["soft, a little embarrassed", "Dat ben ik zelf, hoor. Dat getik.", 1.15]],
    [["gentle and unhurried", "Voor de burgemeester.", 1.15], .3, ["soft, a little sad, knitting on anyway", "Hij wil hem niet, hoor.", 1.2]],
    ("diep en fluweelzacht", "A very large, very gentle man of about fifty-five with a deep, soft, velvety voice, playing a grey wolf who is a tailor in an audio drama for children. Speaks quietly and kindly, as if a baby is asleep in the room.", (75, 135)),
    ("licht en verlegen, bijna een fluistering", "A shy, mild man of about forty with a light, breathy, gentle tenor voice, playing a big wolf who knits, in a comic audio play for children. Hushed, friendly, apologising for his own size.", (115, 200)),
    ("een opa die bromt en glimlacht", "A kind old grandfather of about seventy with a warm, slightly hoarse, rumbling voice, playing a grey wolf who is a tailor, in an audio play for children. Slow, cosy, patient, always a small smile.", (65, 130)))
rol("specht", "Specht", "He", "een timmerman die praat als een hamer", "Hij zegt alles twee keer. Hij voelde iets ronds, en dacht: een ronde poot.",
    [["quick, clipped, like hammer taps", "Schuurmachine. Ja ja. Schuurmachine."], .3, ["quick, curious", "Ik maak alles van hout."], .25, ["short, satisfied", "Zo. Nog een."], .3, ["quick and patient", "Dat zeg je zo. Ja ja."]],
    [["fast and clipped, like hammer taps", "Schuurmachine. Ja ja. Schuurmachine.", .95]],
    [["quick, unembarrassed", "Wielen. Ja ja.", .95], .25, ["working it out as he talks", "Ik voelde iets ronds. Ik dacht: een ronde poot.", .95]],
    [["quick, curious, tap tap", "Hier zit een slinger. Ja ja.", .95], .3, ["slower, impressed", "Een slinger.", 1.05]],
    ("droog en kort, tik tik", "A lean, quick carpenter of about fifty with a dry, sharp, staccato tenor voice, playing a woodpecker in an audio drama for children. Clipped little sentences like hammer taps, matter-of-fact, never stops working.", (110, 195)),
    ("hoog en ratelend", "A wiry little man with a high, rattling, nasal voice, playing a woodpecker in a cartoon for children. Rapid, repeating himself, cheerful, knocking every word into place.", (170, 300)),
    ("laag en hees, met spijkers in zijn mond", "A gruff old workman of about sixty with a low, hoarse, short voice, playing a woodpecker who is a carpenter in a comic audio play for children. Speaks with nails between his lips, few words, good-natured.", (75, 150)))

# ---------- Tenzij ----------
rol("puntkomma", "Puntkomma", "He", "een wezel die te netjes is", "Hij werkte op het stadhuis, tot niemand meer wist waar hij voor was.",
    [["precise, pleased with something small", "Het is een mooi stempel; het past."], .3, ["gentle, matter-of-fact", "Hij ziet u niet; dat is zo."], .3, ["resigned, a small sigh, no self-pity", "Ik ben iemand; ik loop wel om."], .3, ["a little put out, polite", "Dat geeft niet."]],
    [["nervous and very polite, a tiny pause in the middle", "Neemt u mij niet kwalijk;"], .2, ["says his own name with great care", "ik ben Puntkomma.", 1.1]],
    [["a plain fact, neat", "U heeft friet;"], .3, ["another plain fact, left for you to join, deadpan", "hij heeft honger.", 1.1]],
    [["modest, offering something", "Ik kan een brief schrijven;"], .4, ["tired and small, a sentence he has said many times, trailing off", "alleen weet niemand waar ik voor ben.", 1.15]],
    ("jong, dun en nerveus beleefd", "A nervous, very polite young clerk with a light, thin, careful tenor voice, playing a weasel in an audio play for children. Neat, precise, apologetic, a tiny pause in the middle of every sentence.", (130, 215)),
    ("een keurige oude ambtenaar, zacht en droog", "A tidy man of about sixty-five with a soft, low, dry, slightly nasal voice, like an old-fashioned civil servant, playing a weasel in an audio drama for children. Exact, modest, every word filed in the right drawer, hidden warmth.", (80, 140)),
    ("hoog, warm en verlegen, als een jongen die het goed wil doen", "A gentle boyish voice, high, warm and slightly trembling, performed by a young woman, playing a small weasel in an audio drama for children. Well-mannered, shy, hopeful, trying very hard to do it right.", (210, 340)))
rol("otter", "Otter", "He", "een bezorger die nooit iets leest", "Hij zoekt een adres, geeft post aan een standbeeld, en herkent een paal.",
    [["relieved and breezy", "Niemand thuis!"], .2, ["off he goes", "Dacht ik al."], .2, ["delighted, mouth half full", "Van niemand gekregen!"], .2, ["distracted and delighted", "Een gat met een klep."], .2, ["proud of himself, not having read a thing", "Dat zie ik zo."], ["moving on", "Hop!"]],
    [["loud and sunny, arriving", "Post!"], .2, ["guessing without shame", "Voor, eh."], .3, ["cheerful, waving vaguely", "Voor hier ergens."]],
    [["friendly, handing something to a statue", "Alstublieft, meneer."], .2, ["chatty, helpful, completely serious", "U mist een neus, wist u dat?"]],
    [["stopping, looking closely", "Hé."], .4, ["happy recognition, as of an old friend", "Jij bent die paal!", 1.1]],
    ("zonnig, jong en altijd onderweg", "A sunny young man with a loud, bouncy, open tenor voice, playing an otter who delivers parcels in a cartoon for children. Cheerful, careless, always on the move, never doubts himself.", (135, 235)),
    ("zwaar en joviaal, een postbode die met iedereen praat", "A big jovial man of about fifty-five with a broad, deep, booming voice, playing an otter who is a postman in an audio play for children. Hearty, chatty, out of breath from cycling, friendly to everyone and everything.", (80, 150)),
    ("een slome puber met een krakende stem", "A lanky teenage boy with a hoarse, cracking, lazy, sleepy voice, playing an otter with a delivery job in a comic audio play for children. Scatterbrained, cheerful mumble, easily distracted.", (110, 200)))
rol("raaf", "Raaf", "He", "een raaf die slimmer is dan jij, en dat hoor je", "Hij vindt in elke regel een gat. Een bord verbiedt iets aan iedereen, behalve aan Bever. En een keer zegt hij bijna iets aardigs.",
    [["slow, interested, a little too interested", "Ik lees alles."], .4, ["teasing, correcting you", "Dat is geen gat."], .3, ["amused, explaining it far too patiently", "Dat is een zin die te vroeg ophoudt."], .4, ["dry, a raised eyebrow", "Dat had jij ook gezien, denk ik."], .4, ["very dry", "Of niet."]],
    [["slow, a question he already half knows the answer to", "Wie hangt er een bord op om niet gezien te worden?", 1.1]],
    [["reading the exception aloud, slowly", "Behalve Bever.", 1.1], .5, ["announcing it without a smile, perfectly calm, amused underneath", "Ik heet vanaf nu Bever.", 1.1]],
    [["caught off guard, honest", "Waarom?"], .5, ["calm, a plain fact", "Ik kan dat."], .5, ["thoughtful, almost tender, the nearest he comes to a compliment", "Jij ook, dacht ik.", 1.2]],
    ("donker, traag en zeker van zichzelf", "A man of about fifty with a low, dark, silky, slow voice, playing a very clever raven in an audio play for children. Superior, amused, lets every word hang in the air, always one step ahead of you.", (70, 130)),
    ("jong, scherp en een beetje verwaand", "A sharp young man with a quick, dry, crisp, slightly nasal tenor voice, playing a clever raven in a cartoon for children. A know-it-all with a raised eyebrow, biting consonants, bored by slow people.", (130, 220)),
    ("een schorre oude geleerde die om je grinnikt", "An old scholar of about seventy-five with a hoarse, croaking, crackling voice, playing a raven in an audio drama for children. Learned, teasing, a dry chuckle behind every sentence, secretly impressed by you.", (95, 190)))
rol("uil", "Uil", "She", "een uil in de straat waar de letter e verboden is", "Ze naait vlaggen, en kiest elk woord voorzichtig. Bijna zegt ze Peekaa, en dan bedenkt ze zich.",
    [["soft, slow, looking down at you", "Ik zit op mijn tak."], .3, ["mild, weighing every word", "Dit is ons pad."], .3, ["hushed, a finger in the air", "Zacht, zacht."], .3, ["curious, kind", "Wat zoek jij?"], .3, ["pleased, slow", "Dat vind ik mooi."]],
    [["slow, round and sleepy, one eye open", "Hallo.", 1.3], .4, ["curious, every word chosen with care", "Wat wil jij in ons pad?", 1.15]],
    [["puzzled, mild", "Kok?", 1.1], .2, ["amused at the idea", "Wij?", 1.1], .2, ["round and certain", "Nooit."], .3, ["slow, proud, a little amused", "Ik kook, al jaar na jaar.", 1.15]],
    [["greeting, and nearly saying the wrong name, stopping herself", "Dag, P..."], .6, ["tender, tasting his own name for the first time", "dag, Puntkomma.", 1.3]],
    ("oud, zacht en een beetje hol", "A wise old woman of about eighty with a soft, hollow, hooting, low voice, playing an owl in an audio drama for children. Slow, mild, sleepy, weighing every word before she lets it go, very kind.", (120, 190)),
    ("een deftige dame met een warme, volle stem", "A dignified lady of about sixty with a warm, full, velvety, slightly trembling voice, playing an owl in an audio play for children. Courteous, careful, a hostess who pours something warm in every sentence.", (165, 245)),
    ("licht en voorzichtig, ze kiest elk woord op haar tenen", "A shy young woman with a light, breathy, hesitant, high voice, playing an owl in a comic audio play for children. Round-eyed surprise, picks her words on tiptoe, relieved when one fits.", (225, 350)))

# ---------- Bron ----------
rol("enzo", "Enzo", "He", "een vleermuis die alles hoort, en nooit een zin afmaakt...", "Hij vertelt over de rij bij het hotel, heeft te veel friet op, en ziet dat de krant uitverkocht is.",
    [["quick and bright, just landed", "Ik kom net van het dak."], .2, ["whispered, one big ear turned", "Stil eens."], .3, ["confidential, then distracted by a sound", "Niemand slaapt, en niemand zegt iets, en toch..."], .5, ["tossed off lightly", "enzo."], .3, ["inviting, mischievous, trailing off", "En met die knipsels kun je..."], .4, ["light, a shrug", "enzo."]],
    [["excited gossip, pointing with his voice, stops at the best part", "Bij het hotel staat een rij tot aan de..."], .5, ["tossed off lightly, as if it is obvious", "enzo.", 1.1]],
    [["rueful, mouth half full of chips, trailing off", "Dat is het nadeel van..."], .6, ["a small burp held back, sheepish", "enzo.", 1.1]],
    [["amazed, almost whispering", "De kranten zijn allemaal..."], .5, ["even more amazed, lost for words", "Dat is nog nooit..."], .5, ["a happy, breathless little word", "enzo.", 1.1]],
    ("licht en fluisterend, een roddelaar", "A quick, bright young man with a light, whispery, confidential tenor voice, playing a bat who hears everything, in an audio drama for children. Gossipy, excited, trails off as if distracted by a new sound.", (125, 215)),
    ("hoog en fladderig, hij schiet van hot naar her", "A high, squeaky, fluttering, boyish cartoon voice performed by a woman, playing a little bat in an animated series for children. Hyper, darting from one thing to the next, never finishes a thought, giggles at himself.", (230, 400)),
    ("laag, schor en net wakker", "A laid-back man of about thirty with a low, hoarse, sleepy, drawling voice, who has just woken up, playing a bat in a comic audio play for children. Cool, lazy, lets his sentences fall asleep halfway.", (75, 130)))
rol("meeuw", "Meeuw", "He", "een fotograaf die altijd net te laat is", "Hij komt binnen met de foto van het beest. En een keer, aan het eind, is hij op tijd.",
    [["casual, a bit too friendly, like a market seller", "Kijken is gratis."], .2, ["brisk, businesslike", "Tien munten."], .3, ["defensive", "Ik zag hem. Ik was dichtbij."], .3, ["deflating", "Nou ja."], .2, ["muttered", "Dicht genoeg."], .3, ["generous salesman", "Pak hem gerust!"]],
    [["fast salesman patter", "Ik was net te laat."], .2, ["proud of it, as if that is a selling point", "Maar minder te laat dan de rest."]],
    [["bursting in, out of breath, triumphant", "Stop de pers!"], .1, ["proud, panting", "Ik heb hem."], .4, ["deflating", "Nou ja."], .3, ["very small", "Bijna.", 1.1]],
    [["stunned, barely believing it", "Op tijd.", 1.2], .6, ["softer, moved, his voice almost breaking", "Ik was op tijd.", 1.25]],
    ("rauw en luid, als op de markt", "A loud market trader of about forty-five with a rough, raspy voice and a screeching edge, playing a seagull who is a press photographer in an audio play for children. Fast patter, big claims, quickly deflated.", (120, 220)),
    ("jong en gewiekst, door zijn neus, altijd aan het verkopen", "A slick, fast-talking young man with a nasal, brassy, high tenor voice, playing a seagull who is a news photographer in a cartoon for children. Always out of breath, always selling, cheeky and vain.", (140, 250)),
    ("een vermoeide oude havenman met een zacht hart", "A weary old harbour man of about seventy with a low, salty, gravelly voice, playing a seagull who takes photographs in an audio drama for children. Gruff, tired, a big soft heart, sighs before he admits anything.", (70, 125)))
rol("aanhaal", "Aanhaal", "He", "een papegaai die klinkt als een ander", "Hij kent alle kranten uit zijn hoofd en leest jouw kop voor. Dan zit hij voor het eerst buiten, bij de zee, en moet hij zelf een zin maken.",
    [["reading aloud with enormous pleasure", "Beest in gracht!"], .3, ["pleased, tasting the words", "Mooi is dat."], .3, ["innocent, proud of his memory", "Ik heb alles gelezen."], .3, ["matter-of-fact, helpful", "Ik zeg het zoals jij het zegt."], .4, ["suddenly unsure", "En wat zeg ik nu?"]],
    [["quietly proud, no boasting", "Ik heb ze allemaal."], .2, ["counting his treasure", "Alle kranten."], .4, ["stating what he is, simple", "Ik kan ze ook allemaal."]],
    [["a headline read aloud, clear, bright and confident, like a newsreader", "Bijna in het water gevallen."], .6, ["his own voice, sincere, hopeful, really asking", "Het klinkt toch goed?", 1.1]],
    [["his own voice, halting, finding the words one at a time, quiet wonder", "Het is nat", 1.3], .3, ["slowly, overwhelmed", "en het houdt niet op", 1.2], .3, ["softly, amazed that he is part of it", "en ik zit erbij.", 1.3]],
    ("te mooi, als iemand van de radio", "A perfect radio newsreader of about forty with a smooth, glossy, warm baritone voice, playing a parrot who copies everyone, in an audio play for children. Flawless, a little too perfect, innocent and puzzled underneath.", (85, 145)),
    ("schor en krassend, een echte papegaai", "A comic, raspy, squawking, throaty, high-pitched parrot voice performed by a man, playing a parrot in a cartoon for children. Repeats other people's sentences with enormous pleasure, screeching the ends.", (160, 330)),
    ("helder en onschuldig, een kind dat iedereen nadoet", "A clear, bright, curious child's voice performed by a young woman, playing a young parrot who has never been outside, in an audio drama for children. Repeats everything neatly like a good pupil, wide-eyed, sincere.", (210, 340)))
rol("zeehond", "Zeehond", "He", "de gastheer van het hotel, altijd beleefd", "Het hotel zit vol door jouw krant. Hij is zo blij dat hij het bijna niet binnenhoudt.",
    [["bright and eager, bowing", "Tot uw dienst."], .3, ["courteous, helpful", "Ik neem uw jas."], .3, ["just as polite, a fraction slower", "Nog steeds tot uw dienst."], .3, ["warm, then a hasty correction", "U heeft iets gedaan. In de goede zin."]],
    [["overjoyed but impeccably polite", "Daar bent u."], .3, ["apologetic, stepping over luggage", "Vergeeft u mij de koffers."]],
    [["flustered, still courteous", "Ik heb wel een bezemkast,"], .3, ["regretful, completely serious", "maar die is bezet.", 1.1]],
    [["holding in his happiness", "Ik heb geen sleutel meer over,"], .3, ["moved, deeply grateful, a small bow in his voice", "en dat dank ik geheel aan u.", 1.1]],
    ("rond, warm en vol buigingen", "A plump, courteous man of about fifty-five with a round, moist, cushioned baritone voice, playing a seal who runs a hotel in an audio play for children. Bowing with every word, glowing with hospitality, barely holding in his joy.", (85, 155)),
    ("hoog en zenuwachtig, maar altijd beleefd", "A fussy, flustered man of about forty with a high, light, fluttery voice, playing a seal who is a hotel porter in a comic audio play for children. Impeccably polite, always slightly in panic, many small apologies.", (150, 270)),
    ("een fluisterzachte oude butler", "A discreet old butler of about seventy-five with a very soft, low, velvety, almost whispering voice, playing a seal who works in a hotel in an audio drama for children. Calm, dignified, patient, never raises his voice.", (70, 125)))
# verhaal 2: de twee broers op de brug
rol("huib", "Huib", "He", "een oude schildpad die alles telt", "Hij hangt een jas van vijftig jaar geleden aan de lamp, als bewijs. Aan het eind zegt hij tegen zijn broer wat hij al die tijd had moeten zeggen.",
    [["slow, blunt, certain", "Ik. Zes dagen. Dit is de jas."], .4, ["precise, grumbling", "Ik heb het geteld. Alle dagen. Ook de halve."], .3, ["old, stubborn, final", "Die blijft hangen. Als bewijs."], .4, ["dry, offended", "Mijn thee staat nog op tafel."], .3, ["very slow, lower", "Hij begint maar."]],
    [["an old man, slow and blunt, three facts laid down like stones", "Ik. Zes uur. Dit is de jas.", 1.25]],
    [["still indignant after fifty years, dry, quieter at the end", "Zestig minuten. Ik heb mijn thee laten staan.", 1.15]],
    [["after a very long silence, low, gruff, no anger left", "Je had kunnen vragen welke nacht.", 1.3]],
    ("diep en knorrig, elk woord is een steen", "A stubborn old man of about seventy-five with a deep, slow, dry, gravelly voice, playing an old tortoise in an audio drama for children. Blunt, exact, very short sentences laid down like stones, secretly hurt.", (70, 135)),
    ("een schor, hoog mannetje dat alles natelt", "A thin, wiry old man of about eighty with a rather high, hoarse, creaking voice, playing an old tortoise who counts everything, in an audio play for children. Slow, suspicious, precise, grumbling under his breath.", (130, 225)),
    ("breed en brommend, een oude schipper", "A broad, heavy old boatman of about seventy with a rough, warm, rumbling bass voice, playing an old tortoise in a comic audio play for children. Slow, stubborn, few words, a big heart that he hides.", (60, 115)))
rol("siem", "Siem", "He", "zijn broer, die nooit ik zegt maar men", "Hij bewaart alles, ook zijn kladjes. Hij zegt het een keer wel: mij.",
    [["soft, formal, very polite", "Men was op de stoep. Men kan dat ook laten zien."], .4, ["careful, a little sad", "Men gooit nooit iets weg."], .3, ["gentle, honestly puzzled", "Wat is niet duidelijk aan een dinsdag?"], .4, ["soft, almost a smile", "Jij ook."], .3, ["polite, hesitant", "Dat vindt men zelf ook niet leuk."]],
    [["an old man, soft and careful, formal, hiding behind the word 'men'", "Men was er. Men kan dat aantonen, want men gooit nooit iets weg.", 1.1]],
    [["honestly not understanding, a little hurt, careful diction", "Dinsdag is voorbij, en dan is het twaalf uur. Wat is daar onduidelijk aan?", 1.1]],
    [["starts formal", "Dat is van men.", 1.2], 1.0, ["small and bare, the only time he says it", "Van mij.", 1.4]],
    ("zacht, deftig en voorzichtig", "A gentle, refined old man of about seventy-five with a soft, light, slightly trembling tenor voice, playing an old tortoise in an audio drama for children. Formal, careful diction, shy, a little sad, very polite.", (110, 195)),
    ("een dromerige oude dichter", "A dreamy old poet of about seventy with a warm, airy, melodious baritone voice, playing an old tortoise in an audio play for children. Long soft vowels, courteous, wistful, never raises his voice.", (80, 150)),
    ("dun en door zijn neus, heel netjes", "A very polite, thin old gentleman of about eighty with a high, nasal, fluting voice, playing an old tortoise in a comic audio play for children. Prim, exact, easily hurt, hides behind good manners.", (150, 265)))

# Het programma luistert meer naar het gevoel dan naar de beschrijving (een schorre man die haast heeft werd een piepstem). Daarom staat dit label voor elk stukje regie.
TOON = {
    "krul": ["deep, warm old man's voice", "high, light, soft little child's voice", "nasal, dry, slightly high male voice"],
    "haas": ["light young man's voice", "tiny, high, squeaky voice", "low, hoarse, gravelly older man's voice, never high"],
    "geit": ["low, flat, dry woman's voice", "high, nasal, bleating young woman's voice", "thin, cracked old woman's voice"],
    "eend": ["bright, nasal, quacky woman's voice", "wobbly, fluting old lady's voice", "deep, husky, low woman's voice, never high"],
    "mier": ["tiny, very high, sharp little girl's voice", "crisp, dry old lady's voice", "low, hoarse, gruff woman's voice"],
    "haan": ["husky, dignified older man's tenor voice", "bright, ringing, nasal young man's voice", "thin, scratchy, precise old gentleman's voice"],
    "koe": ["low, round, warm, slow woman's voice, never high", "full, dreamy, slow young woman's voice", "very deep, broad, husky woman's voice, never high"],
    "schaap": ["soft, quavering, gentle woman's voice", "high, shaky, trembling old lady's voice", "light, airy, lazy young girl's voice"],
    "haak": ["low, dry, gravelly man's voice, under his breath", "light, sharp, quick young man's voice, hushed", "thin, croaky old man's voice, hushed"],
    "reiger": ["deep, resonant, stately man's voice", "high, reedy, nasal old man's voice, upper class", "smooth, light, polished man's voice"],
    "bever": ["clear, firm woman's voice", "low, husky, smoky older woman's voice", "high, bright, quick young woman's voice"],
    "luiaard": ["extremely deep, soft bass voice", "light, hazy, dreamy young man's voice", "thin, creaky old man's voice"],
    "nachtegaal": ["clear, high, silvery young man's voice, lilting", "deep, rich, rolling old stage actor's voice", "soft, husky, low young man's voice, close by"],
    "hamster": ["warm, round, muffled woman's voice", "tiny, high, chirpy woman's voice", "low, husky, sturdy older woman's voice"],
    "wolf": ["deep, soft, velvety man's voice, very quiet", "light, breathy, gentle young man's voice, hushed", "warm, hoarse, rumbling old man's voice, gentle"],
    "specht": ["dry, sharp, clipped man's voice", "high, rattling, nasal little man's voice", "low, hoarse, gruff old man's voice"],
    "puntkomma": ["light, thin, careful young man's voice", "soft, low, dry older man's voice", "high, warm, boyish voice"],
    "otter": ["bright, open young man's voice", "broad, deep, booming man's voice", "hoarse, cracking teenage boy's voice"],
    "raaf": ["low, dark, silky man's voice", "sharp, dry, nasal young man's voice", "hoarse, croaking old man's voice"],
    "uil": ["soft, hollow, low old woman's voice", "warm, full, velvety lady's voice", "light, high, breathy, careful young woman's voice"],
    "enzo": ["light, quick young man's voice, confidential", "high, squeaky, fluttering little voice", "low, hoarse, sleepy man's voice"],
    "meeuw": ["rough, raspy, loud man's voice", "nasal, brassy, high young man's voice", "low, gravelly, weary old man's voice"],
    "aanhaal": ["smooth, glossy, warm male newsreader's voice", "raspy, squawking, throaty parrot voice", "clear, bright, high child's voice"],
    "zeehond": ["round, plump, warm man's voice", "high, light, fluttery man's voice", "very soft, low, velvety old man's voice"],
    "huib": ["deep, slow, gravelly old man's voice", "high, hoarse, creaky old man's voice", "very deep, broad, rumbling old man's voice"],
    "siem": ["soft, light, trembling old man's voice, refined", "warm, airy, melodious old man's voice", "high, thin, nasal old gentleman's voice"]}
for k, T in TOON.items():
    for s, t in zip(R[k]["stemmen"], T): s["toon"] = t
R["krul"]["stemmen"][1]["stem"] = "A five-year-old child with a high, light, soft, airy little voice, playing a small snail in an audio drama for very young children. Slow, sleepy and gentle, full of quiet wonder, always a tiny smile."
R["krul"]["stemmen"][2]["stem"] = "A droll man of about forty with a dry, nasal, rather high, pinched voice and a lazy drawl, playing a snail in a comic audio play for young children. Slow, deadpan, never surprised by anything, secretly very kind."
R["haak"]["stemmen"][1]["stem"] = "A sly young man in his twenties with a light, sharp, quick tenor voice, playing a magpie in an audio drama for children. Hushed, hurried secrets from the corner of his mouth, crisp consonants, nosy, teasing."
R["nachtegaal"]["stemmen"][2]["stem"] = "A shy, melancholy man of about thirty with a soft, low, husky voice, playing a nightingale who writes poems at night in an audio drama for children. Tender, wistful, very close to the microphone, with a gentle singing melody."
R["bever"]["stemmen"][2]["stem"] = "A girl of about twelve with a high, bright, quick, slightly nasal voice, playing a beaver who invents machines in a cartoon for children. Eager, exact, speeding up when she is proud."
R["haas"]["stemmen"][2] |= dict(f0=(80, 175), proef_tempo=1.45)      # met haast bedacht werd hij te hoog
R["haas"]["stemmen"][2]["stem"] = "A hurried old man of about sixty with a low, hoarse, raspy, crackling voice, like a market seller who is late, playing a hare in a comic audio play for young children. Mutters and rattles on, panting, big-hearted."
# na de eerste proef: Puntkomma 3 was niet hoog, en Otter 2 niet zwaar
R["puntkomma"]["stemmen"][2] |= dict(f0=(200, 330), toon="high, clear, warm little boy's voice", stem="A polite boy of about nine with a high, clear, warm, slightly trembling voice, playing a small weasel in an audio drama for children. Well-mannered, shy, hopeful, trying very hard to do it right.")
R["otter"]["stemmen"][1] |= dict(toon="very deep, broad, booming man's voice", proef_tempo=1.35)
# Haas en Eend: met haast en uitroeptekens bedacht klonken ze alle drie hetzelfde. Daarom een rustige proeftekst, en regie die vlug is zonder omhoog te schieten.
HAAS = [["in a hurry, but calm", "Ik heb geen tijd."], .3, ["matter-of-fact, out of breath", "Ik loop al de hele dag, en ik ben nog steeds niet moe."], .3, ["explaining, friendly", "Je moet gewoon niet stil staan."], .3, ["pleased", "Dan is het zo gedaan."]]
R["haas"]["stemmen"][0] |= dict(f0=(140, 240), cfg=1.5, proef=HAAS, proef_tempo=.95, toon="light, easygoing young man's voice", zinnen=dict(
    gewoon=[["quick and casual, running past", "Kun je wel zwemmen?", .85], ["quick, friendly, proud of his present", "Ik heb een boot voor je!", .85]],
    grappig=[["quick, interested", "Soep?", .95], ["quick, casual, already walking off", "Ik ben al weg!", .85]],
    gevoel=[["out of breath, worried", "Te zwaar!", .95], ["quick and tense, out of breath", "Er moet er één uit!", .85], ["quick, laughing it off", "Ik was toch al nat!", .85]]))
R["haas"]["stemmen"][2] |= dict(f0=(85, 165), cfg=1.4, proef=HAAS, proef_tempo=1.0, zinnen=dict(
    gewoon=[["muttering in a hurry, out of breath", "Kun je wel zwemmen?", .92], ["proud, wheezing", "Ik heb een boot voor je!", .92]],
    grappig=[["short, interested, a low grunt", "Soep?", 1.0], ["gruff, turning away, in a hurry", "Ik ben al weg!", .9]],
    gevoel=[["worried, panting, a low warning", "Te zwaar!", 1.0], ["hurried grumbling", "Er moet er één uit!", .92], ["a hoarse chuckle in his voice", "Ik was toch al nat!", .92]]))
R["eend"]["stemmen"][1] |= dict(f0=(165, 265), proef=[["hard of hearing, kind", "Wat zeg je, kind?"], .3, ["surprised, sure she heard it right", "Een muts?"], .3, ["cheerful, a little deaf", "Die heb ik niet nodig."], .3, ["proud, chatting", "Ik zwem al mijn hele leven, en ik ben nog nooit nat geweest."]])
# ---------- uit Los ----------
# Deze twee koos de eigenaar al voor Los (Das 1, en Punt als leesstem). Ze staan in geen menu; zo kunnen andere spellen ze ook gebruiken. Hun beschrijving staat in wie.json, met hun voorbeeld uit Los.
R["das"] = dict(naam="Das", hij="He", wie="een das", uitleg="", zinnen=dict(gewoon=[["", "", 1.05]]), stemmen=[dict(wat="Das 1 uit Los", stem="", f0=(60, 130), toon="very deep, soft, rumbling man's voice", cfg=1.7)])
R["lees"] = dict(naam="de leesstem", hij="She", wie="wie de woorden zegt", uitleg="", zinnen=dict(gewoon=[["", "", 1.0]]), stemmen=[dict(wat="de leesstem uit Los", stem="", f0=(180, 330), toon="bright, warm young woman's voice", cfg=1.4)])
