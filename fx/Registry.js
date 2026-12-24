.pragma library
// Effect registry: id -> name, pack, family, hold duration (s), reference demo scene.
// Ported from the kit's reference/effects.json; the order is the panel order within each pack.

var effects = [
  { id: "snow",       name: "Snowfall",           pack: "christmas", family: "particles",   hold: 1.0, glyphs: "❄*·+", file: "SnowEffect.qml" },
  { id: "lights",     name: "String Lights",      pack: "christmas", family: "vector",      hold: 1.0, glyphs: "✦✧·*", file: "LightsEffect.qml" },
  { id: "holly",      name: "Holly",              pack: "christmas", family: "vector",      hold: 1.3, glyphs: "❄*·+", file: "VineEffect.qml" },
  { id: "candy",      name: "Candy Cane",         pack: "christmas", family: "field",       hold: 1.3, glyphs: "❄*·+", file: "CandyEffect.qml" },
  { id: "sleigh",     name: "Santa Sleigh",       pack: "christmas", family: "vector",      hold: 1.0, glyphs: "✦*·+", file: "SleighEffect.qml" },
  { id: "frost-xmas", name: "Frost",              pack: "christmas", family: "vector",      hold: 1.2, glyphs: "✳✴❄·*", file: "FrostEffect.qml" },
  { id: "orn",        name: "Ornaments",          pack: "christmas", family: "vector",      hold: 1.2, glyphs: "○●·*", file: "OrnEffect.qml" },
  { id: "gift",       name: "Gift Wrap",          pack: "christmas", family: "vector",      hold: 1.3, glyphs: "✦+·*", file: "GiftEffect.qml" },
  { id: "aurora",     name: "Aurora",             pack: "christmas", family: "field",       hold: 1.0, glyphs: "~≈·*", file: "AuroraEffect.qml" },
  { id: "stardust",   name: "Stardust",           pack: "christmas", family: "field",       hold: 1.0, glyphs: "✦✧·+", file: "StardustEffect.qml" },
  { id: "hearth",     name: "Hearth Glow",        pack: "christmas", family: "shader", hold: 1.1, glyphs: "✦·*^", file: "ShaderFx.qml", label: "light", bracket: "ora" },
  { id: "icicles",    name: "Icicles",            pack: "christmas", family: "shader", hold: 1.2, glyphs: "❄|·*", file: "ShaderFx.qml", label: "light", lm: 0.4, halo: 0.8, bracket: "cyn" },
  { id: "gingerbread",name: "Gingerbread",        pack: "christmas", family: "shader", hold: 1.2, glyphs: "✦*·+", file: "ShaderFx.qml", label: "light", lm: 0.8, halo: 0.8, bracket: "yel", holdInk: "dark" },
  { id: "snowglobe",  name: "Snow Globe",         pack: "christmas", family: "shader", hold: 1.1, glyphs: "❄*·○", file: "ShaderFx.qml", label: "light", lm: 0.5, bracket: "blu" },
  { id: "cocoa",      name: "Cocoa Steam",        pack: "christmas", family: "shader", hold: 1.2, glyphs: "~°·*", file: "ShaderFx.qml", label: "light", lm: 0.8, bracket: "ora" },
  { id: "tinsel",     name: "Tinsel",             pack: "christmas", family: "shader", hold: 1.1, glyphs: "✦✧~·", file: "ShaderFx.qml", label: "darkhold", halo: 0.6, bracket: "yel" },
  { id: "northstar",  name: "North Star",         pack: "christmas", family: "shader", hold: 1.2, glyphs: "✦✧·+", file: "ShaderFx.qml", label: "light", lm: 0.5, bracket: "yel" },
  { id: "knit",       name: "Winter Knit",        pack: "christmas", family: "shader", hold: 1.3, glyphs: "×v·+", file: "ShaderFx.qml", label: "light", lm: 0.8, halo: 0.95, bracket: "red" },

  { id: "dither",     name: "Flow Dither",        pack: "classic",   family: "field",       hold: 1.0, glyphs: "░▒▓█▚▞", file: "DitherEffect.qml" },
  { id: "ink",        name: "Ink Bleed",          pack: "classic",   family: "simulation",  hold: 1.0, glyphs: "·∴∵:", file: "InkEffect.qml" },
  { id: "rd",         name: "Reaction–Diffusion", pack: "classic",   family: "simulation",  hold: 1.1, glyphs: "·∘○◌●◍", file: "RdEffect.qml" },
  { id: "wave",       name: "Liquid",             pack: "classic",   family: "simulation",  hold: 1.0, glyphs: "~≈∿∽", file: "WaveEffect.qml" },
  { id: "thermal",    name: "Thermal",            pack: "classic",   family: "field",       hold: 1.2, glyphs: "°·∘•", file: "ThermalEffect.qml" },
  { id: "melt",       name: "Pixel-Sort Melt",    pack: "classic",   family: "content",     hold: 1.0, glyphs: "▏▎▍▌▋▊", file: "MeltEffect.qml" },
  { id: "phosphor",   name: "Phosphor",           pack: "classic",   family: "field",       hold: 1.0, glyphs: "01#$%&", file: "PhosphorEffect.qml" },
  { id: "led",        name: "LED Matrix",         pack: "classic",   family: "field",       hold: 1.0, glyphs: "·•●○◦", file: "LedEffect.qml" },
  { id: "flow",       name: "Flow Field",         pack: "classic",   family: "particles",   hold: 1.0, glyphs: "·∙∘°⁘", file: "FlowEffect.qml" },
  { id: "ascii",      name: "ASCII Stream",       pack: "classic",   family: "field",       hold: 1.0, glyphs: ".:-=+*#%@", file: "AsciiEffect.qml" },
  { id: "vine",       name: "Vine Bloom",         pack: "classic",   family: "vector",      hold: 1.3, glyphs: "❀✿·~", file: "VineEffect.qml" },
  { id: "ripple", name: "Ripple Tank", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "caustics", name: "Caustics", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "galaxy", name: "Spiral Galaxy", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "ridgelines", name: "Ridgelines", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "dotsphere", name: "Dot Sphere", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "fireworks", name: "Fireworks", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "yel" },
  { id: "stainedglass", name: "Stained Glass", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "clockwork", name: "Clockwork", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "ora" },
  { id: "bubbles", name: "Bubbles", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "vinyl", name: "Vinyl", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "hypno", name: "Hypno Spiral", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "ocean", name: "Ocean Waves", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "blu" },
  { id: "mandala", name: "Mandala", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "yel" },
  { id: "cymatics", name: "Cymatics", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "tileflip", name: "Tile Flip", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "grn" },
  { id: "oilslick", name: "Oil Slick", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "attractor", name: "Strange Attractor", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "sparkler", name: "Sparkler", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "ora" },
  { id: "jellyfish", name: "Jellyfish", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "isowave", name: "Isometric Wave", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "julia", name: "Julia Set", pack: "classic", family: "shader", hold: 1.1, glyphs: "*+o.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "blackhole", name: "Black Hole", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "nebula", name: "Nebula", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "comets", name: "Comets", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "constellation", name: "Constellation", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "quasar", name: "Quasar", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "ringworld", name: "Ringed Planet", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "supernova", name: "Supernova", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "eclipse", name: "Eclipse", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "solarflare", name: "Solar Flare", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "asteroids", name: "Asteroid Belt", pack: "cosmos", family: "shader", hold: 1.1, glyphs: ".*o+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "cyn" },
  { id: "laser", name: "Laser Show", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "disco", name: "Mirror Ball", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "dancefloor", name: "Dance Floor", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "plasmaball", name: "Plasma Globe", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "hologram", name: "Hologram", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "visualizer", name: "Radial Visualizer", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "neonsign", name: "Neon Tube", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "snake", name: "Neon Snake", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "glowsticks", name: "Glowsticks", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "neonrain", name: "Neon Rain", pack: "neon", family: "shader", hold: 1.1, glyphs: "+*=-", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "mag" },
  { id: "pendulum", name: "Pendulum Wave", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "bounce", name: "Bounce", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "fountain", name: "Fountain", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "strings", name: "Strings", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "equalizer", name: "Equalizer", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "vortex", name: "Vortex", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "swarm", name: "Swarm", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "orbits", name: "Orbits", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "helix", name: "Helix", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "spiro", name: "Spirograph", pack: "kinetic", family: "shader", hold: 1.1, glyphs: "o.*+", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "synthwave", name: "Synthwave", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "pulsar", name: "Pulsar", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "magnet", name: "Field Lines", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "kaleido", name: "Kaleidoscope", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "moire", name: "Moiré", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "truchet", name: "Truchet", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "fireflies", name: "Fireflies", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "lissajous", name: "Lissajous", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "prism", name: "Prism", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "inkswirl", name: "Ink Swirl", pack: "flux", family: "shader", hold: 1.1, glyphs: "~=-.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "acc" },
  { id: "shockwave", name: "Shockwave", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.7, bracket: "cyn" },
  { id: "ribbons", name: "Ribbons", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.9, bracket: "mag" },
  { id: "ferrofluid", name: "Ferrofluid", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 1.0 },
  { id: "lavalamp", name: "Lava Lamp", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.9, bracket: "ora" },
  { id: "dotfield", name: "Dot Field", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.7 },
  { id: "murmuration", name: "Murmuration", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "ora" },
  { id: "tunnel", name: "Tunnel", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.8, bracket: "mag" },
  { id: "liquid", name: "Liquid", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.9, bracket: "cyn" },
  { id: "splitflap", name: "Split-Flap", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 1.0, bracket: "yel" },
  { id: "shatter", name: "Shatter", pack: "motion", family: "shader", hold: 1.1, glyphs: "~-:.", file: "ShaderFx.qml", label: "light", halo: 0.7, bracket: "cyn" }
]

var packs = ["christmas", "classic", "cosmos", "neon", "kinetic", "flux", "motion", "seasonal"]
var packNames = { christmas: "Christmas", classic: "Classic", cosmos: "Cosmos", neon: "Neon", kinetic: "Kinetic", flux: "Flux", motion: "Motion", seasonal: "Seasonal" }
function packName(p) { return packNames[p] || p }
var kinds = ["button", "row", "tile", "art"]

// Mix-mode defaults per pack: a kind whose chosen effect is outside the active pack falls back here.
var defaultMix = {
  christmas: { button: "candy", row: "lights", tile: "snow", art: "sleigh" },
  classic:   { button: "sparkler", row: "ridgelines", tile: "isowave", art: "galaxy" },
  cosmos:    { button: "comets", row: "constellation", tile: "blackhole", art: "nebula" },
  neon:      { button: "neonsign", row: "laser", tile: "dancefloor", art: "hologram" },
  kinetic:   { button: "strings", row: "pendulum", tile: "equalizer", art: "orbits" },
  flux:      { button: "prism", row: "pulsar", tile: "synthwave", art: "kaleido" },
  motion:    { button: "shockwave", row: "ribbons", tile: "ferrofluid", art: "lavalamp" }
}

function byId(id) {
  for (var i = 0; i < effects.length; i++) if (effects[i].id === id) return effects[i]
  return null
}

function has(id) { return byId(id) !== null }

// Effects not ported yet render with a plain accent reveal, so every id always shows something.
function fileFor(id) {
  var e = byId(id)
  return "effects/" + (e && e.file ? e.file : "PlaceholderEffect.qml")
}
function glyphsFor(id) { var e = byId(id); return e && e.glyphs ? e.glyphs : "*·+" }
function holdFor(id) { var e = byId(id); return e ? e.hold : 1.0 }
function nameFor(id) { var e = byId(id); return e ? e.name : id }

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

// The effect a control of `kind` shows for the given settings (pack, mode, effect, mix).
function effectFor(settings, kind, date) {
  var p = resolvePack(settings.pack, date)
  if (settings.mode === "single" && has(settings.effect)) return settings.effect
  var id = settings.mix ? settings.mix[kind] : ""
  var e = byId(id)
  if (e && (e.pack === p || kind === "art")) return id
  var d = defaultMix[p] || defaultMix.christmas
  return d[kind] || d.tile
}

// Next / previous effect id within a pack, wrapping. An id outside the pack starts at its first effect.
function step(pack, id, dir, date) {
  var ids = idsInPack(pack, date)
  if (ids.length === 0) return id
  var i = ids.indexOf(id)
  if (i < 0) return ids[0]
  return ids[(i + (dir < 0 ? ids.length - 1 : 1)) % ids.length]
}
