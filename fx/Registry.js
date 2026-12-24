.pragma library
// Effect registry: id -> name, pack, family, hold duration (s), reference demo scene.
// Ported from the kit's reference/effects.json; the order is the panel order within each pack.

var effects = [
  { id: "snow",       name: "Snowfall",           pack: "christmas", family: "particles",   hold: 1.0 },
  { id: "lights",     name: "String Lights",      pack: "christmas", family: "vector",      hold: 1.0 },
  { id: "holly",      name: "Holly",              pack: "christmas", family: "vector",      hold: 1.3 },
  { id: "candy",      name: "Candy Cane",         pack: "christmas", family: "field",       hold: 1.3 },
  { id: "sleigh",     name: "Santa Sleigh",       pack: "christmas", family: "vector",      hold: 1.0 },
  { id: "frost-xmas", name: "Frost",              pack: "christmas", family: "vector",      hold: 1.2 },
  { id: "orn",        name: "Ornaments",          pack: "christmas", family: "vector",      hold: 1.2 },
  { id: "gift",       name: "Gift Wrap",          pack: "christmas", family: "vector",      hold: 1.3 },
  { id: "aurora",     name: "Aurora",             pack: "christmas", family: "field",       hold: 1.0 },
  { id: "stardust",   name: "Stardust",           pack: "christmas", family: "field",       hold: 1.0 },

  { id: "dither",     name: "Flow Dither",        pack: "classic",   family: "field",       hold: 1.0 },
  { id: "ink",        name: "Ink Bleed",          pack: "classic",   family: "simulation",  hold: 1.0 },
  { id: "rd",         name: "Reaction–Diffusion", pack: "classic",   family: "simulation",  hold: 1.1 },
  { id: "wave",       name: "Liquid",             pack: "classic",   family: "simulation",  hold: 1.0 },
  { id: "thermal",    name: "Thermal",            pack: "classic",   family: "field",       hold: 1.2 },
  { id: "melt",       name: "Pixel-Sort Melt",    pack: "classic",   family: "content",     hold: 1.0 },
  { id: "phosphor",   name: "Phosphor",           pack: "classic",   family: "field",       hold: 1.0 },
  { id: "led",        name: "LED Matrix",         pack: "classic",   family: "field",       hold: 1.0 },
  { id: "flow",       name: "Flow Field",         pack: "classic",   family: "particles",   hold: 1.0 },
  { id: "ascii",      name: "ASCII Stream",       pack: "classic",   family: "field",       hold: 1.0 },
  { id: "vine",       name: "Vine Bloom",         pack: "classic",   family: "vector",      hold: 1.3 },
  { id: "bracket",    name: "Bracket",            pack: "classic",   family: "qml",         hold: 1.0 },
  { id: "flame",      name: "Flame",              pack: "classic",   family: "simulation",  hold: 1.2 },
  { id: "matrix",     name: "Matrix Rain",        pack: "classic",   family: "field",       hold: 1.2 },
  { id: "frost",      name: "Frost",              pack: "classic",   family: "vector",      hold: 1.3 },
  { id: "electric",   name: "Electric",           pack: "classic",   family: "vector",      hold: 1.2 },
  { id: "arcade",     name: "Arcade",             pack: "classic",   family: "vector",      hold: 1.3 },
  { id: "jade",       name: "Crystal Jade",       pack: "classic",   family: "field",       hold: 1.25 }
]

var packs = ["christmas", "classic", "seasonal"]
var kinds = ["button", "row", "tile", "art"]

function byId(id) {
  for (var i = 0; i < effects.length; i++) if (effects[i].id === id) return effects[i]
  return null
}

function has(id) { return byId(id) !== null }

// "seasonal" resolves to christmas in December, classic otherwise.
function resolvePack(pack, date) {
  if (pack !== "seasonal") return pack
  var d = date || new Date()
  return d.getMonth() === 11 ? "christmas" : "classic"
}

function idsInPack(pack, date) {
  var p = resolvePack(pack, date)
  var out = []
  for (var i = 0; i < effects.length; i++) if (effects[i].pack === p) out.push(effects[i].id)
  return out
}

// Next / previous effect id within a pack, wrapping. An id outside the pack starts at its first effect.
function step(pack, id, dir, date) {
  var ids = idsInPack(pack, date)
  if (ids.length === 0) return id
  var i = ids.indexOf(id)
  if (i < 0) return ids[0]
  return ids[(i + (dir < 0 ? ids.length - 1 : 1)) % ids.length]
}
