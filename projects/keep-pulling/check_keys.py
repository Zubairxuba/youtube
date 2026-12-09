# offline check: every key list in part1/Part.lua is in time order (no Luau on this machine)
import json, re
beats = json.load(open('beats.json')); tl = open('Timeline.lua').read()
ev = {k: float(v) for k, v in re.findall(r'(\w+) = ([\d.]+)', tl[tl.index('T.ev = {'):].split('}')[0])}
starts = {int(n): float(s) for n, s in re.findall(r'\{line = (\d+), start = ([\d.]+), stop = [\d.]+, sayStart', tl)}
L = lambda n, d=0: starts[n] + d
E = lambda i, d=0: ev[i] + d
BT = lambda l, k: next(b['start'] for b in beats if b['line'] == l and b['k'] == k)
env = dict(L=L, E=E, BT=BT, slip=E('slip2'), slam=E('slam3'), fly=E('yank12', .05), stir=E('wakes1', -.25), wake=E('wakes1'), END=float(re.search(r'T.END = ([\d.]+)', tl)[1]) + 9)
env['sitFrom'] = L(14, .45)
src = open('part1/Part.lua').read()
TIME = re.compile(r'\{(?:jump = true, )?((?:(?:BT|L|E)\((?:[^()]*)\)|slip|slam|fly|stir|wake|END|\d+(?:\.\d+)?)(?: [+-] [\d.]+)?)(?=[,}])')
bad = 0
for name in ['sam', 'mom', 'juno', 'grandpa', 'head', 'handL', 'handR', 'cradle', 'crowd', 'ropes']:
    i = re.search(r'local %s = (keys\()?\{' % name, src).start()
    block = src[i:src.index('\n}' , i)]
    ts = [eval(m, env) for line in block.split('\n')[1:] if not line.strip().startswith('--') for m in TIME.findall(line) if not re.fullmatch(r'\d+(\.\d+)?', m) or m == '0']
    for a, b in zip(ts, ts[1:]):
        if b < a - 1e-6: print(name, 'out of order: %.3f then %.3f' % (a, b)); bad += 1
    print(name, len(ts), 'keys')
print('FAIL' if bad else 'OK')
