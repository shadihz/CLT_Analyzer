"""Split runValidation.m into one local function per %% section (U2). Usage: splitval.py in.m out.m [report]"""
import re, sys, collections
src, dst = sys.argv[1], sys.argv[2]
L = open(src, encoding='utf-8').read().split('\n')
fstarts = [i for i, l in enumerate(L) if l.startswith('function ')]
body, tail = L[:fstarts[1]], L[fstarts[1]:]
secs = [i for i, l in enumerate(body) if l.startswith('%%')]
KEY = set('if elseif else end for while switch case otherwise try catch function return break continue global persistent'.split())
def strip(l):
    l = re.sub(r"(?<![\w\)\]\}\.'])'[^'\n]*'", "''", l)      # strings (not transposes)
    l = re.sub(r'"[^"\n]*"', '""', l)
    return l.split('%')[0]
def stmts(l):                                                  # split at top-level ; and ,
    out, d, cur = [], 0, ''
    for ch in l:
        if ch in '([{': d += 1
        elif ch in ')]}': d -= 1
        if ch in ';,' and d == 0: out.append(cur); cur = ''
        else: cur += ch
    out.append(cur); return out
ID = re.compile(r'(?<![\.\w])([A-Za-z]\w*)')
def analyse(line):
    """sequence of ('use', name) / ('set', name) events of one line in execution order"""
    ev = []
    for s in stmts(strip(line)):
        m = re.match(r'^\s*for\s+([A-Za-z]\w*)\s*=(.*)$', s)
        if m:
            ev += [('use', t) for t in ID.findall(m.group(2))] + [('set', m.group(1))]; continue
        m = re.match(r'^\s*\[([^\]=]*)\]\s*=(?!=)(.*)$', s)
        if m:
            ev += [('use', t) for t in ID.findall(m.group(2))]
            for x in re.split(r'[,\s]+', m.group(1).strip()):
                b = re.match(r'^([A-Za-z]\w*)(.*)$', x)
                if b:
                    if b.group(2): ev.append(('use', b.group(1)))
                    ev.append(('set', b.group(1)))
            continue
        m = re.match(r'^\s*([A-Za-z]\w*)((?:\s*(?:\.\w+|\([^=]*\)|\{[^=]*\}))*)\s*=(?!=)(.*)$', s)
        if m and m.group(1) not in KEY:
            ev += [('use', t) for t in ID.findall(m.group(2))]
            ev += [('use', t) for t in ID.findall(m.group(3))]
            if m.group(2).strip(): ev.append(('use', m.group(1)))   # indexed / field assignment modifies an existing value
            ev.append(('set', m.group(1))); continue
        ev += [('use', t) for t in ID.findall(s)]
    return ev
names, ranges = [], []
starts = secs + [len(body)]
for k in range(len(secs)):
    m = re.match(r'%%\s*([A-Z]+[0-9]*)', body[secs[k]]); n = m.group(1) if m else 'S%d' % k
    while n in names: n = n + '2'
    names.append(n); ranges.append((starts[k], starts[k + 1]))
pre = (0, secs[0])
assignedAll = set()
for l in body:
    for e, t in analyse(l):
        if e == 'set': assignedAll.add(t)
owner, imports, exports = {}, {}, collections.defaultdict(set)
def scan(nm, a, b):
    here, imp = set(), collections.defaultdict(set)
    for i in range(a, b):
        if body[i].startswith('function'): continue
        for e, t in analyse(body[i]):
            if e == 'use' and t in assignedAll and t not in here and t in owner: imp[owner[t]].add(t)
            if e == 'set': here.add(t)
    for t in here: owner[t] = nm
    return imp
preStart = next(i for i, l in enumerate(body) if l.startswith('if nargin'))
imports['PRE'] = scan('PRE', preStart + 1, secs[0])
for n, (a, b) in zip(names, ranges):
    imports[n] = scan(n, a, b)
    for o, vs in imports[n].items(): exports[o] |= vs
for n in ['PRE'] + names:
    exports[n].discard('rows')
    for o in imports[n]: imports[n][o].discard('rows')
out = []
hdr = body[:preStart + 1]                                           # function line, help, nargin line
out += [re.sub(r'^function results = runValidation\(verbose\)', 'function results = runValidation(verbose,groups)', l) for l in hdr if not l.startswith('if nargin')]
out += ["if nargin < 1, verbose = true; end",
        "if nargin < 2 || isempty(groups), groups = {%s}; end" % ','.join("'%s'" % n for n in names),
        "addpath(genpath(fileparts(fileparts(mfilename('fullpath')))));",
        "fixture('reset'); rows = cell(0,7);",
        "for g = cellstr(groups), [rows,ws] = feval(str2func(['v_' g{1}]),rows); fixture(g{1},ws); end"]
fin = None
for i in range(len(body) - 1, -1, -1):
    if body[i].startswith('results = cell2table'): fin = i; break
out += body[fin:]                                                     # results table, printing, end of main function
out.append('')
def unpack(n):
    lines = []
    for o, vs in sorted(imports[n].items()):
        if not vs: continue
        lines.append("fx_ = fixture('%s'); " % o + ' '.join('%s = fx_.%s;' % (v, v) for v in sorted(vs)))
    return lines
def pack(n):
    vs = sorted(exports[n])
    return ['ws = struct();'] + (['ws.%s = %s;' % (v, v) for v in vs] if vs else [])
blocks = [('PRE', '% shared start values (environment, failure settings, T300/5208)', (preStart + 1, secs[0]))] + \
         [(n, body[a].replace('%%', '%', 1), (a + 1, b)) for n, (a, b) in zip(names, ranges)]
for n, title, (a, b) in blocks:
    code = body[a:b]
    if n == names[-1] or n == 'D':
        code = [l for l in code]
    if n == names[-1]:
        k = next((j for j, l in enumerate(code) if l.startswith('results = cell2table')), len(code))
        code = code[:k]
    if n == 'PRE':
        code = [re.sub(r'^rows = cell\(0,7\); ', '', l) for l in code]
    out += ['function [rows,ws] = v_%s(rows)' % n, title] + unpack(n) + [l for l in code if l.strip() != ''] + pack(n) + ['end', '']
out += ['function ws = fixture(name,ws)',
        '% shared values of a validation group, computed once: the group runs when another group needs it first; fixture(name,ws) stores it',
        'persistent cache',
        "if strcmp(name,'reset'), cache = struct(); return; end",
        'if isempty(cache), cache = struct(); end',
        'if nargin > 1, cache.(name) = ws; return; end',
        "if ~isfield(cache,name), [~,cache.(name)] = feval(str2func(['v_' name]),cell(0,7)); end",
        'ws = cache.(name);',
        'end', '']
out += tail
open(dst, 'w', encoding='utf-8', newline='').write('\n'.join(out))
if len(sys.argv) > 3:
    for n in ['PRE'] + names:
        print('%-6s imports %s  exports %s' % (n, {o: sorted(v) for o, v in imports[n].items() if v}, sorted(exports[n])))
