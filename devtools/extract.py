# Move line ranges of a MATLAB file word for word into new nested functions placed after a given line.
# usage: calibre-debug -e extract.py -- file spec.json
# spec: {"after": L, "ops": [{"start": s, "end": e, "call": [lines], "header": "...", "pre": [lines], "post": [lines], "dedent": n}]}
# lines are 1-based and refer to the ORIGINAL file; "after" is the line after which the new functions go (the parent's end).
import json, sys, io
fn, specfn = sys.argv[1], sys.argv[2]
with io.open(fn, encoding='utf-8', newline='') as f:
    txt = f.read()
nl = '\r\n' if '\r\n' in txt else '\n'
lines = txt.split(nl)
spec = json.load(io.open(specfn, encoding='utf-8'))
ops = sorted(spec['ops'], key=lambda o: o['start'])
for a, b in zip(ops, ops[1:]):
    assert a['end'] < b['start'], 'overlapping ranges'
assert all(o['end'] < spec['after'] for o in ops)
new_funcs = []
for o in ops:
    if 'header' not in o:                      # plain replacement (or deletion with call = [])
        continue
    body = lines[o['start'] - 1:o['end']]
    d = o.get('dedent', 0)
    body = [l[d:] if l[:d].strip() == '' else l for l in body]
    new_funcs += [''] + [o['header']] + o.get('pre', []) + body + o.get('post', []) + ['    end']
out = lines[:spec['after']] + new_funcs + lines[spec['after']:]
for o in sorted(ops, key=lambda o: -o['start']):
    out[o['start'] - 1:o['end']] = o['call']
with io.open(fn, 'w', encoding='utf-8', newline='') as f:
    f.write(nl.join(out))
print('moved %d blocks' % len(ops))
