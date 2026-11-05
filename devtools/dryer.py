#!/usr/bin/env python3
"""Structural duplication finder for the MATLAB code (ub-mode lever; replaces 'dryer').

  python3 devtools/dryer.py [pkgdir] [threshold]

Identifiers become I (keywords kept), numbers N, strings and comments are dropped. Reported:
  1. pairs of functions whose 5-token shingle sets have Jaccard similarity >= threshold (default 0.8), both at least 40 tokens;
  2. runs of at least 6 code lines that occur, normalised, in two places or more.
"""
import os, re, sys, itertools, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pkgtool import strip_line, mfiles

KEYS = set('function if elseif else end for while switch case otherwise try catch return break continue global persistent'.split())
TOK = re.compile(r"[A-Za-z_]\w*|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+|\S")

def norm(line):
    out = []
    for t in TOK.findall(strip_line(line)):
        if t[0].isalpha() or t[0] == '_': out.append(t if t in KEYS else 'I')
        elif t[0].isdigit() or (t[0] == '.' and len(t) > 1): out.append('N')
        else: out.append(t)
    return out

def functions(root, rel):
    """(name, first line, tokens) of every function in a file: a function runs to the next 'function' line."""
    lines = open(os.path.join(root, rel), encoding='utf-8', errors='replace').read().split('\n')
    starts = [i for i, l in enumerate(lines) if re.match(r'\s*function\b', l)]
    out = []
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = re.match(r'\s*function\s+(?:\[?[^=]*\]?\s*=\s*)?(\w+)', lines[s])
        out.append((m.group(1) if m else '?', s + 1, [t for l in lines[s:e] for t in norm(l)]))
    return out, lines

def shingles(toks, k=5):
    return {tuple(toks[i:i + k]) for i in range(len(toks) - k + 1)}

def main():
    args = sys.argv[1:]
    thr = float(args.pop()) if args and re.match(r'^\d*\.\d+$', args[-1]) else 0.8
    root = args[0] if args else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    fun, win = [], collections.defaultdict(list)
    for rel in mfiles(root):
        fs, lines = functions(root, rel)
        fun += [(rel, n, l, shingles(t)) for n, l, t in fs if len(t) >= 40]
        code = [(i + 1, ' '.join(norm(l))) for i, l in enumerate(lines)]
        code = [(i, s) for i, s in code if s and s != 'end']
        for j in range(len(code) - 5):
            key = '\n'.join(s for _, s in code[j:j + 6])
            if len(key) > 60: win[key].append((rel, code[j][0]))
    print('== function pairs with similarity >= %.2f' % thr)
    pairs = []
    for a, b in itertools.combinations(fun, 2):
        if min(len(a[3]), len(b[3])) < thr * max(len(a[3]), len(b[3])): continue   # Jaccard cannot reach thr
        s = len(a[3] & b[3]) / len(a[3] | b[3])
        if s >= thr: pairs.append((s, a, b))
    for s, a, b in sorted(pairs, key=lambda p: -p[0]):
        print('%.2f  %s:%d %s  <->  %s:%d %s' % (s, a[0], a[2], a[1], b[0], b[2], b[1]))
    print('== repeated blocks (6+ normalised code lines in 2+ places)')
    sigs = sorted({tuple(sorted(locs)) for locs in win.values() if len(locs) >= 2})
    runs = collections.OrderedDict()                          # consecutive windows at the same places merge into one run
    for sig in sigs:
        prev = tuple((f, l - 1) for f, l in sig)
        start, n = runs.pop(prev, (sig, 5))
        runs[sig] = (start, n + 1)
    out = sorted(runs.values(), key=lambda v: -v[1])
    for start, n in out:
        print('%3d lines  ' % n + '  |  '.join('%s:%d' % fl for fl in start))
    print('%d function pairs, %d repeated blocks' % (len(pairs), len(out)))

if __name__ == '__main__':
    main()
