"""Draws the signs the main font lacks into assets/fonts/Signs.ttf: a raised
minus and an empty box. Needs fontTools. Run from the project folder."""

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen


def shape(*boxes):
    """Boxes as (left, bottom, right, top); every second one cuts a hole."""
    pen = TTGlyphPen(None)
    for i, (left, bottom, right, top) in enumerate(boxes):
        points = [(left, bottom), (left, top), (right, top), (right, bottom)]
        if i % 2:
            points.reverse()
        pen.moveTo(points[0])
        for point in points[1:]:
            pen.lineTo(point)
        pen.closePath()
    return pen.glyph()


glyphs = {
    ".notdef": (shape(), 300),
    "raisedminus": (shape((25, 505, 235, 570)), 260),
    "emptybox": (shape((60, -30, 700, 610), (130, 40, 630, 540)), 760),
}
font = FontBuilder(1000, isTTF=True)
font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap({0x207B: "raisedminus", 0x25A2: "emptybox"})
font.setupGlyf({name: glyph for name, (glyph, _) in glyphs.items()})
table = font.font["glyf"]
font.setupHorizontalMetrics(
    {name: (width, getattr(table[name], "xMin", 0)) for name, (_, width) in glyphs.items()})
font.setupHorizontalHeader(ascent=1078, descent=-524)
font.setupNameTable({"familyName": "Signs", "styleName": "Regular"})
font.setupOS2(sTypoAscender=1078, sTypoDescender=-524, usWinAscent=1078, usWinDescent=524)
font.setupPost()
font.save("assets/fonts/Signs.ttf")
