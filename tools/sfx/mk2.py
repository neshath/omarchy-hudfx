# usage: python3 tools/sfx/mk2.py id [id...]  — builds fx/shaders/sfx_<id>.frag from tools/sfx/src/<id>.glsl
import sys, os
G = os.path.dirname(os.path.abspath(__file__))
common = open(os.path.join(G, 'common.glsl')).read()
head = open(os.path.join(G, 'sfx_head.glsl')).read().replace('//#common', common)
main = open(os.path.join(G, 'sfx_main.glsl')).read()
# motion layer strength per effect (see motionDisp in sfx_head.glsl); surfaces full, text/UI effects gentler
MOTION = {
    # design
    'swiss': 0.8, 'riso': 1.0, 'mesh': 1.0, 'bauhaus': 0.9, 'opart': 1.2, 'glass': 1.0, 'isometric': 0.7,
    'kinetic': 0.8, 'guilloche': 1.2,
    # material
    'chrome': 1.0, 'aluminium': 1.0, 'holo': 1.2, 'obsidian': 1.0, 'pave': 0.9, 'walnut': 1.0, 'ceramic': 1.0,
    'mercury': 0.8, 'silk': 1.2, 'leather': 0.9,
    # kinetic / flux (own motion; the membrane only where it suits)
    'kaleido': 0.6, 'inkswirl': 0.8, 'moire': 0.4, 'truchet': 0.5, 'synthwave': 0.35, 'magnet': 0.5, 'vortex': 0.5,
    # racing
    'carbon': 1.0, 'kerb': 0.6, 'livery': 0.9, 'checkered': 1.0, 'apex': 0.6, 'nightrace': 0.6, 'telemetry': 0.5,
    # terminal
    'caret': 0.4, 'tiling': 0.5, 'gitgraph': 0.5, 'contrib': 0.7, 'btop': 0.5, 'keycaps': 0.6, 'statusline': 0.35,
    'bootlog': 0.4, 'diff': 0.4, 'pipes': 0.5,
    # classic
    'halftone': 1.0, 'topo': 1.0, 'cells': 1.0, 'plasma': 1.0, 'hexgrid': 1.0, 'circuit': 0.8, 'bokeh': 0.8,
    'scope': 0.6, 'rain': 0.8,
}
for i in sys.argv[1:]:
    body = open(os.path.join(G, 'src', i + '.glsl')).read()
    mm = ('#define FX_MOTION %.2f\n' % MOTION[i]) if i in MOTION else ''
    open(os.path.join(G, '..', '..', 'fx', 'shaders', 'sfx_%s.frag' % i), 'w').write(head.replace('%ID%', i) + body + '\n' + mm + main)
print('built', len(sys.argv) - 1)
