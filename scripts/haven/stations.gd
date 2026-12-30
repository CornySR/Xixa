extends RefCounted

enum Place { GATE, FORGE, LAB, MARKET, CHEST, ARMORY, BOOK, TROPHIES }
const NAMES := ["Abstiegsportal", "Schmiede", "Alchemielabor", "Händler", "Lagertruhe",
		"Waffenkammer", "Bestiarium", "Trophäen"]
const HELP := ["Wähle dein Ziel", "Baupläne anfertigen und verbessern", "Tränke aus Kräutern brauen",
		"Rohstoffe kaufen und verkaufen", "Vorrat prüfen und Gürtel bestücken", "Waffenmods vergleichen und einsetzen",
		"Feinde und Schwächen studieren", "Funde und Rekorde ansehen"]
const TINT := [Color("56ffe1"), Color("ffa252"), Color("a8ff84"), Color("ffce72"),
		Color("66d7ff"), Color("ed9667"), Color("ca9cff"), Color("ffc963")]
const SPOTS := [Vector3(0, 0, -8.45), Vector3(-6.75, 0, 5), Vector3(-6.75, 0, 0),
		Vector3(-6.75, 0, -5), Vector3(6.75, 0, 5), Vector3(6.75, 0, 0),
		Vector3(6.75, 0, -5), Vector3(0, 0, 8.86)]
const ICONS := [
	["       +", "      +#+", "     +# #+", "    +#   #+", "   +#  +  #+", "  +#  +#+  #+",
	" +#  +###+  #+", "+#  +#####+  #+", " +#  +###+  #+", "  +#  +#+  #+", "   +#  +  #+",
	"    +#   #+", "     +# #+", "      +#+", "       +"],
	["    +++++++", "    #######", "           + +", "  +           +", "     +++++++++", "+++++#########",
	" ###########", "  +########", "     #####", "      ###", "     +###+", "    +#####+", "   #########"],
	["     +++++", "     #####", "      # #", "      # #", "   +  # #   +", "     #   #", "    #     #",
	"   #  +##+ #", "  #+#######+#", "  #++######+#", "  #+####+####", "   #########", "    +++++++"],
	["   +   ++  +", "    #+###+#", "     #####", "    +++++++", "     #####", "    ###+###", "   ###+ +###",
	"  ###+   +###", "  ##+  #  +##", "  ###+   +###", "  ####+ +####", "   ####+####", "    +++++++"],
	["", "  +++++++++++", " +##+#####+##+", " ###+#####+###", " ###+#####+###", " +++++++++++++",
	"      +++", " ++++++#++++++", " ###+#+++#+###", " ###+#####+###", " ###+#####+###", " +++++++++++++"],
	["", "           +++", "      +  +++#+", "  +   +++###+", "  ##+++####+", "  +######+", "   +####+",
	"   +###++", "  +##+ ##+", " +##+  +##+", " +##+   +##+", " +#+     ++", "  +"],
	["", " ++++     ++++", " #####   #####", " #++++#+#++++#", " ##  ##+##  ##", " #++++#+#++++#",
	" ##  ##+##  ##", " #++++#+#++++#", " ######+######", " +++++#+#+++++", "      +#+", "       +"],
	["   +++++++++", "   #########", " ++###+ +###++", " # ####+#### #", " # ####+#### #", "  #+#######+#",
	"   +#######+", "     #####", "      ###", "       #", "      +#+", "     +###+", "   +++++++++"],
]
const HONORS := [
	["     +++++", "   ++#######", "  ++###+###o#", "  +###+ +###o", " +###+   +###o", " +##+  +  +##o",
	" +#+  +++  +#o", " +##+  +  +##o", " +###+   +###o", "  +###+ +###o", "  +####+###oo", "   ++#####oo", "     ooooo"],
	preload("res://scripts/crypt/elite.gd").CROWN, ICONS[Place.BOOK], ICONS[Place.TROPHIES],
	["      +++", "     +###+", "    +## ##+", "    +#   #+", "    +## ##+", "     +###+", "      +#+", "      +#+",
	"      +#+", "      +####", "      +#+", "      +####", "      +#+"],
	[" +     +     +", " +#+  +++  +#+", " +##++###++##+", "  +#########+", " +++#######+++",
	" +#++#####++#+", " +###++#++###+", "  +#  +#+  #+", "  ++  +#+  ++", "  +#########+",
	"    +##+##+", "   +#+   +#+", "    +#+++#+"],
	["       +", "      +#+", " +     +     +", "++#   +#+   #++", " +#+ +###+ +#+", " +#++#####++#+",
	"  +#########+", "  ++###+###++", "   +##+o+##+", "   +###+###+", "   +++++++++", "    +##o##+", "   +++++++++"],
]
const MEDALS := [Color("dc8c4e"), Color("e95365"), Color("b595ff"), Color("ffc059"), Color("45ebee"), Color("a6ff76"), Color("ff427e")]
const MERCHANT := [
	"          ooooo", "        ooaaaaao", "       oaaeaeaaao", "      oaaeaaaaaaao", "     oaaeaabbbaaabo",
	"     oaeabbbbbbbbao", "    oaeabbgggggbbbao", "    oaaabgdddddgbaao", "    oabbgdsssssdbgbo", "    obbgdsysysysdgbo",
	"    obagdyyysyyydgbo", "    obbggddsssddggbo", "   obbaabggdddggbaabo", "  oabbaaeabgggbaeaabbo",
	" oaaabbbbaaegeaaabbbaao", " oeaaabbbbgggggbbbaaaeo", "oaeeaaabbggyyyggbbaaaaeo", "oaaeeaaaabgycygbaaaaeeao",
	"obbaeeaaabggyggaaaaeeabo", "obbaaeaaabbgggbbaaaeabbo", "obbbbaaabgggggggbbaabbbo", " oobbbaaggdddddggaabbbo",
	"   obbaagdooooodgaabbo", "  obbbaagdgggggdgaabbbo", "  obbbaagggggggggaabbbo", " oabbbaagdgggddggaabbbao",
	" oabbbaabdddddddbbaabbbo", " oabbbbaabdddddbbaabbbbo", " obbbbbaaabbbbabbaaabbbo", " obbbbbaaaabbbaaaabbbbbo",
	" obbbbbaaaabbbbaaaabbbbo", " oaaaaaaaaaaaaaaaaaaaaao", " oeeeeeeeeeeeeeeeeeeeeeo", " ooooooooddoooddoooooooo",
]
static var glyphs := {}
static var merchant: Texture2D


static func icon(index: int) -> Texture2D:
	if not glyphs.has(index):
		glyphs[index] = _pixels(ICONS[index], 15, {"+": Color("fff7d9"), "#": TINT[index]})
	return glyphs[index]


static func award(index: int) -> Texture2D:
	var key := index + ICONS.size()
	if not glyphs.has(key):
		glyphs[key] = _pixels(HONORS[index], 15, {"+": Color("fff0bc"), "#": MEDALS[index], "o": Color("854d32")})
	return glyphs[key]


static func trader() -> Texture2D:
	if merchant:
		return merchant
	merchant = _pixels(MERCHANT, 25, {"o": Color("151024"), "a": Color("7d3857"), "b": Color("382543"),
			"d": Color("3c202a"), "e": Color("c55a50"), "g": Color("cd833d"), "y": Color("ffe6a0"),
			"c": Color("55ffe7"), "s": Color("ae6244")})
	return merchant


static func _pixels(rows: Array, width: int, palette: Dictionary) -> Texture2D:
	var pixels := Image.create(width, maxi(width, rows.size()), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in mini(rows[y].length(), width):
			var mark: String = rows[y][x]
			if palette.has(mark):
				pixels.set_pixel(x, y, palette[mark])
	return ImageTexture.create_from_image(pixels)
