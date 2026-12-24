# usage: python3 tools/sfx/mk2.py id [id...]  — builds fx/shaders/sfx_<id>.frag from tools/sfx/src/<id>.glsl
import sys, os
G = os.path.dirname(os.path.abspath(__file__))
common = open(os.path.join(G, 'common.glsl')).read()
head = open(os.path.join(G, 'sfx_head.glsl')).read().replace('//#common', common)
main = open(os.path.join(G, 'sfx_main.glsl')).read()
for i in sys.argv[1:]:
    body = open(os.path.join(G, 'src', i + '.glsl')).read()
    open(os.path.join(G, '..', '..', 'fx', 'shaders', 'sfx_%s.frag' % i), 'w').write(head.replace('%ID%', i) + body + '\n' + main)
print('built', len(sys.argv) - 1)
