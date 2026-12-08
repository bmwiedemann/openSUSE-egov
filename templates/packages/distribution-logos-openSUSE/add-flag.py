#!/usr/bin/python3
"""Add a national flag badge to an SVG logo or wallpaper.

usage: add-flag.py [--flag de|si] [--like ID] FILE X Y WIDTH

Inserts a 32:22 flag badge with a white border just before </svg>, its
top-left corner at (X, Y).  With --like ID, the coordinates are those of
the element with id="ID" (the flag gets the same transform), e.g. to
place it next to a logo embedded in a wallpaper.
"""
import re
import sys

FRAME = ('<rect x="0" y="0" width="32" height="22" rx="2" ry="2" '
         'fill="#ffffff" stroke="#000000" stroke-width="1.5"/>')
FLAGS = {
    # Germany: black, red, gold
    'de': ('Deutschland', '''
  <rect x="2" y="2" width="28" height="6" fill="#000000"/>
  <rect x="2" y="8" width="28" height="6" fill="#dd0000"/>
  <rect x="2" y="14" width="28" height="6" fill="#ffce00"/>'''),
    # Slovenia: white, blue, red with a simplified coat of arms (blue
    # shield with red rim, white Triglav, three gold stars) towards the
    # hoist, over the white and blue stripes
    'si': ('Slovenija', '''
  <rect x="2" y="2" width="28" height="6" fill="#ffffff"/>
  <rect x="2" y="8" width="28" height="6" fill="#005da4"/>
  <rect x="2" y="14" width="28" height="6" fill="#ed1c24"/>
  <path d="M7.2 3.6 H13.8 V9.4 Q13.8 12.4 10.5 13.6 Q7.2 12.4 7.2 9.4 Z" fill="#005da4" stroke="#ed1c24" stroke-width="0.7"/>
  <path d="M8 10.6 L9.6 7.6 L10.5 8.8 L11.4 7 L13 10.6 Q11.8 12.1 10.5 12.6 Q9.2 12.1 8 10.6 Z" fill="#ffffff"/>
  <circle cx="9.3" cy="5.1" r="0.55" fill="#ffd700"/>
  <circle cx="10.5" cy="5.7" r="0.55" fill="#ffd700"/>
  <circle cx="11.7" cy="5.1" r="0.55" fill="#ffd700"/>'''),
}

args = sys.argv[1:]
code, like = 'de', None
while args and args[0].startswith('--'):
    opt, value, args = args[0], args[1], args[2:]
    if opt == '--flag':
        code = value
    elif opt == '--like':
        like = value
    else:
        sys.exit(f'unknown option {opt}')
path, x, y, w = args[0], *map(float, args[1:4])
title, body = FLAGS[code]

flag = (f'<g id="flag-{code}" transform="translate({x:g} {y:g}) scale({w / 32:g})">\n'
        f'  <title>{title}</title>\n  {FRAME}{body}\n </g>')

data = open(path, encoding='utf-8').read()
if re.search(r'id="flag-[a-z]+"', data):
    sys.exit(f'{path}: already has a flag')
if like:
    m = re.search(r'<g\s+transform="([^"]*)"\s+id="' + re.escape(like) + '"', data)
    if not m:
        sys.exit(f'{path}: no <g transform=... id="{like}">')
    flag = f'<g transform="{m.group(1)}">{flag}</g>'
i = data.rindex('</svg>')
open(path, 'w', encoding='utf-8').write(data[:i] + flag + '\n' + data[i:])
