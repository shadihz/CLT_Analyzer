"""Move every function after the runner of validation/runValidation.m to validation/private/<name>.m (X71a).
Usage: calibre-debug -e devtools/splitgroups.py -- <repo root>
Word for word, except fileparts(mfilename('fullpath')) -> fileparts(fileparts(...)) (the files sit one folder deeper).
Comment lines just above a function go with that function. Refuses (SystemExit) before writing anything unless the counts match
and the non-blank lines of the written files, with the substitution undone, equal those of the original after the runner."""
import os, re, sys
root = sys.argv[1]
src = os.path.join(root, 'validation', 'runValidation.m')
dst = os.path.join(root, 'validation', 'private')
raw = open(src, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in raw else '\n'
L = raw.split(nl)
OLD, NEW = "fileparts(mfilename('fullpath'))", "fileparts(fileparts(mfilename('fullpath')))"
starts = [i for i, l in enumerate(L) if l.startswith('function ')]
if len(starts) != 130: raise SystemExit(f'expected 130 functions, found {len(starts)}')
def head(i):                                                   # first line of the block of the function starting at line i
    while i > 0 and (not L[i - 1].strip() or L[i - 1].lstrip().startswith('%')): i -= 1
    return i
bounds = [head(i) for i in starts[1:]] + [len(L)]
runner = L[:bounds[0]]
files, nsub = [], 0
for j, i in enumerate(starts[1:]):
    m = re.match(r'function\s+(?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?(\w+)', L[i])
    if not m: raise SystemExit('cannot read the name on line %d' % (i + 1))
    block = L[bounds[j]:bounds[j + 1]]
    while block and not block[-1].strip(): block.pop()
    while block and not block[0].strip(): block.pop(0)
    nsub += sum(l.count(OLD) for l in block)
    files.append((m.group(1), [l.replace(OLD, NEW) for l in block]))
names = [n for n, _ in files]
if len(set(names)) != len(names): raise SystemExit('duplicate function names')
if nsub != 16: raise SystemExit(f'expected 16 path substitutions, found {nsub}')
clash = [n for n in names if os.path.exists(os.path.join(dst, n + '.m'))]
if clash: raise SystemExit('target files exist: ' + ', '.join(clash))
back = [l.replace(NEW, OLD) for _, b in files for l in b if l.strip()]
if back != [l for l in L[bounds[0]:] if l.strip()]: raise SystemExit('moved text differs from the original')
while runner and not runner[-1].strip(): runner.pop()
for n, b in files:
    open(os.path.join(dst, n + '.m'), 'w', encoding='utf-8', newline='').write(nl.join(b) + nl)
open(src, 'w', encoding='utf-8', newline='').write(nl.join(runner) + nl)
print(f'moved {len(files)} functions to validation/private, {nsub} path substitutions, runner {len(runner)} lines')
