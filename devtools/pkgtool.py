#!/usr/bin/env python3
"""CLT Analyzer developer tool (no MATLAB needed).

  python3 devtools/pkgtool.py check   [pkgdir]          static checks of the whole package
  python3 devtools/pkgtool.py modules [pkgdir]          regenerate docs/MODULES.md
  python3 devtools/pkgtool.py zip     [pkgdir] out.zip  rebuild the delivery zip (top folder CLT_Analyzer)
  python3 devtools/pkgtool.py restore in.zip   destdir  extract a delivered zip into a working folder
pkgdir defaults to the folder above devtools/. Exit code 0 = all checks passed.
"""
import os, re, sys, zipfile, collections

HERE = os.path.dirname(os.path.abspath(__file__))
KW = r'\b(function|if|for|while|switch|try|end)\b'

def strip_line(l):                       # remove strings and comments
    return re.sub(r"'[^'\n]*'", "''", l).split('%')[0]

def balance(text):
    d = 0
    for l in text.split('\n'):
        l = strip_line(l); prev = None
        while prev != l:                 # collapse (), {}, [] so that "end" inside indexing is ignored
            prev = l; l = re.sub(r'[\(\{\[][^\(\)\{\}\[\]]*[\)\}\]]', 'X', l)
        for k in re.findall(KW, l): d += -1 if k == 'end' else 1
    return d

def mfiles(root):
    out = []
    for r, _, fs in os.walk(root):
        if os.sep + 'devtools' in r: continue
        for f in fs:
            if f.endswith('.m'): out.append(os.path.relpath(os.path.join(r, f), root))
    return sorted(out)

def parse_rules(root):                    # layering rules are read from validation/checkDependencies.m
    t = open(os.path.join(root, 'validation', 'checkDependencies.m')).read()
    seg = t[t.index('allowed = struct('):t.index('files = dir')]
    return {m.group(1): re.findall(r"'(\w+)'", m.group(2)) for m in re.finditer(r"'(\w+)',\{\{(.*?)\}\}", seg)}

def func_table(root):
    mod, vis = {}, {}
    for p in mfiles(root):
        parts = p.split(os.sep)
        if len(parts) == 1: continue
        mod[parts[-1][:-2]] = parts[0]; vis[parts[-1][:-2]] = 'private' if 'private' in parts else 'public'
    return mod, vis

def check(root):
    errs = []; files = mfiles(root); rules = parse_rules(root); mod, vis = func_table(root)
    # 1 balance + one function per file
    for p in files:
        raw = open(os.path.join(root, p)).read()
        if balance(raw) != 0: errs.append('unbalanced blocks: ' + p)
        tops = re.findall(r"^function (?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?(\w+)", raw, re.M)
        if not tops or tops[0] != os.path.basename(p)[:-2]: errs.append('first function name <> file name: ' + p)
        if os.sep in p and p.split(os.sep)[0] not in ('validation',) and len(tops) > 1:
            errs.append('local functions outside validation (split them): ' + p)
    # 2 layering rules and private visibility
    for p in files:
        parts = p.split(os.sep); fm = 'gui' if len(parts) == 1 else parts[0]; fn = parts[-1][:-2]
        raw = open(os.path.join(root, p)).read(); txt = '\n'.join(strip_line(l) for l in raw.split('\n'))
        local = set(re.findall(r"^function (?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?(\w+)", raw, re.M))
        for n in mod:
            if n == fn or n in local: continue
            if re.search(r"\b" + n + r"\s*\(", txt) or re.search(r"@" + n + r"\b", txt):
                tm = mod[n]
                if vis[n] == 'private' and tm != fm: errs.append(f'{p} uses private {n} of {tm}')
                elif tm != fm and tm not in rules.get(fm, []): errs.append(f'{p}: module {fm} may not call {tm} ({n})')
    # 3 GUI: handles used but never assigned, duplicate top-level creations, grids with too many children
    gui = open(os.path.join(root, 'CLT_Laminate_Analyzer.m')).read(); lines = gui.split('\n')
    end_main = [i for i, l in enumerate(lines) if l.startswith('end   % ====')]
    top = '\n'.join(strip_line(l) for l in lines[:end_main[0]]) if end_main else ''
    allt = '\n'.join(strip_line(l) for l in lines)
    used = set(re.findall(r"\b((?:ed|dd|cb|tbl|ax|txt|btn|lb)[A-Z]\w*)\b", allt))
    for h in sorted(used):
        if not re.search(r"\b" + h + r"\s*(?:\([^)]*\))?\s*=", allt): errs.append('GUI handle never assigned: ' + h)
    cnt = collections.Counter(m.group(1) for l in lines[:end_main[0]] if not l.startswith((' ', '%'))
                              for m in re.finditer(r"\b(\w+)\s*=\s*(?:ui\w+|gobjects)\(", strip_line(l)))
    for h, c in cnt.items():
        if c > 1: errs.append('GUI handle created more than once: ' + h)
    grids = {m.group(1): int(m.group(2)) * int(m.group(3)) for m in re.finditer(r"\b(\w+)\s*=\s*uigridlayout\(\w+,\[(\d+) (\d+)\]\)", top)}
    for g, cells in grids.items():
        n = len(re.findall(r"\bui\w+\(\s*" + g + r"\s*[,)]", top))
        if n > cells and g not in ('gLoad', 'gMech'): errs.append(f'GUI grid {g}: {n} children for {cells} cells')
    for cb in set(re.findall(r"@\(~,~\)\s*(\w+)\(", gui)):
        if not re.search(r"^\s*function (?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?" + cb + r"\b", gui, re.M) and cb not in mod:
            errs.append('callback not defined: ' + cb)
    # 4 material library: 26 fields per row, names consistent with matNames and the examples
    lib = open(os.path.join(root, 'materials', 'materialLibrary.m')).read()
    blk = lib[lib.index('lib = {'):lib.index('};', lib.index('lib = {'))]; names = []
    for line in blk.split('\n')[1:]:
        if not line.strip() or line.strip().startswith('%'): continue
        t = re.sub(r"'[^']*'", "'S'", line).rstrip(';'); f = [x.strip() for x in t.split(',')]
        ok = len(f) == 26 and f[23] == "'S'" and all(re.match(r'^-?[\d.]+$', x) for x in f[2:23] + f[24:26])
        if not ok: errs.append('library row malformed: ' + line[:60])
        names.append(f[1])
    mn = open(os.path.join(root, 'materials', 'matNames.m')).read()
    keys = set(re.findall(r"^m\.(\w+)\s*=", mn, re.M))
    if len(names) != len(set(names)): errs.append('duplicate library rows')
    ex = open(os.path.join(root, 'materials', 'exampleLibrary.m')).read()
    for k in set(re.findall(r"\bm\.(\w+)", ex)): 
        if k not in keys: errs.append('example uses unknown material key m.' + k)
    return errs, len(files)

def modules(root):
    rows = []
    for r, _, fs in os.walk(root):
        for f in sorted(fs):
            if not f.endswith('.m') or r == root or os.sep + 'devtools' in r: continue
            parts = os.path.relpath(r, root).split(os.sep); m = parts[0]
            if m in ('validation', 'docs'): continue
            t = open(os.path.join(r, f)).read().split('\n'); doc = ''
            for l in t[1:8]:
                if l.startswith('%') and not l.startswith('% Module:'): doc = l.lstrip('% ').strip(); break
            rows.append((m, f[:-2], 'private' if 'private' in parts else 'public', t[0], doc))
    rules = parse_rules(root)
    md = ['# Module reference (generated by devtools/pkgtool.py modules)\n',
          'Layering rules (from validation/checkDependencies.m): ' + '; '.join(f'{k} -> {", ".join(v) or "nothing"}' for k, v in rules.items()) + '.\n']
    for m in sorted({x[0] for x in rows}):
        md.append(f"\n## {m}\n\n| function | visibility | signature | purpose |\n|---|---|---|---|")
        for x in sorted(y for y in rows if y[0] == m):
            md.append(f"| `{x[1]}` | {x[2]} | `{x[3].replace('function ', '')}` | {x[4]} |")
    open(os.path.join(root, 'docs', 'MODULES.md'), 'w').write('\n'.join(md) + '\n')

def make_zip(root, out):
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for r, _, fs in os.walk(root):
            if '__pycache__' in r: continue
            for f in sorted(fs):
                full = os.path.join(r, f); z.write(full, os.path.join('CLT_Analyzer', os.path.relpath(full, root)))

def restore(zp, dest):
    z = zipfile.ZipFile(zp)
    for n in z.namelist():
        if n.endswith('/'): continue
        dst = os.path.join(dest, n.split('/', 1)[1]); os.makedirs(os.path.dirname(dst), exist_ok=True)
        open(dst, 'wb').write(z.read(n))
    print('restored to', dest)

if __name__ == '__main__':
    a = sys.argv[1:]
    if not a: print(__doc__); sys.exit(1)
    cmd = a[0]; root = os.path.abspath(a[1]) if len(a) > 1 and cmd in ('check', 'modules', 'zip') else os.path.abspath(os.path.join(HERE, '..'))
    if cmd == 'check':
        e, n = check(root); print(f'{n} .m files checked'); [print('ERROR:', x) for x in e]
        print('ALL CHECKS PASSED' if not e else f'{len(e)} problem(s)'); sys.exit(1 if e else 0)
    elif cmd == 'modules': modules(root); print('docs/MODULES.md written')
    elif cmd == 'zip': make_zip(root, a[2] if len(a) > 2 else 'CLT_Analyzer.zip'); print('zip written')
    elif cmd == 'restore': restore(a[1], a[2])
    else: print(__doc__)
