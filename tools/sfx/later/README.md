# Shader effects set aside

Sources for ShaderFx effects that are not in the plugin right now (the owner kept the Christmas pack and the
original reference set and wants the rest built later). They build exactly like the live ones:
move a file back to `tools/sfx/src/`, run `python3 tools/sfx/mk2.py <id>`, compile the `.frag` with `qsb`,
and add its row to `fx/Registry.js`.

The released 1.2.0 versions (Cosmos, Neon, Kinetic, Flux, Motion and Classic 30–50) are here, plus eight
unfinished retro tech sketches: crt, vhs, copper, demoplasma, starfield, wirecube, nixie, segment.
