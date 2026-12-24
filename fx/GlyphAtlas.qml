import QtQuick

// A one-row texture atlas of glyphs, drawn once (white on transparent) for the text-grid shaders
// (ASCII Stream, Matrix Rain). Hidden; sample it through a ShaderEffectSource.
Canvas {
  id: atlas
  property string glyphs: " .:"
  property int cellW: 7
  property int cellH: 12
  property int fontPx: 10
  property int weight: 500
  property string family: "JetBrainsMono Nerd Font"
  width: Math.max(1, glyphs.length * cellW)
  height: cellH
  visible: false
  renderStrategy: Canvas.Cooperative
  onGlyphsChanged: requestPaint()
  onPaint: {
    var c = getContext("2d")
    c.reset(); c.clearRect(0, 0, width, height)
    c.fillStyle = "#ffffff"
    c.font = weight + " " + fontPx + "px '" + family + "', monospace"
    c.textAlign = "center"; c.textBaseline = "middle"
    for (var i = 0; i < glyphs.length; i++) c.fillText(glyphs[i], i * cellW + cellW / 2, cellH / 2 + 0.5)
  }
}
