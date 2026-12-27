"""Generate the fixed R07 mask certificate from the published supplement.
Usage: python3 -I -B build_bounds.py Paper_XX_R07_Supplement.zip [--check]
All parsing and the reduction of the data to 81 supports are outside Lean.
"""
import csv, io, json, sys
from collections import defaultdict
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile

def check(b):
    if not b:
        raise ValueError('R07 bounds input or replay mismatch')

src = Path(sys.argv[1])
check(sha256(src.read_bytes()).hexdigest() == '69c360a48db97ea866d558f5033ce7dedd5219ab55276d25a22e07512cbee18e')
with ZipFile(src) as z:
    models = json.loads(z.read('analysis/models.json'))
    rows = list(csv.DictReader(io.StringIO(z.read('analysis/coverage.csv').decode())))
    panels = json.loads(z.read('results/panels.json'))
pool = sorted({int(r['p']) for r in rows})
supports = defaultdict(set)
for r in rows:
    for x in r['excluded'].split(':'):
        if x:
            supports[r['model'],int(x)].add(int(r['p']))
raw = [frozenset(supports[m['model'],i]) for m in models for i in range(1,1<<m['d'])]
check(len(raw)==2951 and all(raw) and len(set(raw))==2822 and len(pool)==20)
clauses = []
for s in sorted(set(raw),key=lambda u:(len(u),sorted(u))):
    if all(not c<=s for c in clauses):
        clauses.append(s)
forced = sorted(p for s in clauses if len(s)==1 for p in s)
opt = [p for p in pool if p not in forced]
check(len(clauses)==81 and forced==[17,37,47,79] and len(opt)==16)
check(all(any(c<=s for c in clauses) for s in raw))
check(all(c in raw and (len(c)==1 or c.isdisjoint(forced)) for c in clauses))
check(len(panels)==28 and all(set(forced)<=set(s)<=set(pool) and len(s)==len(set(s))==13 for s in panels))
winning = [sum(1<<i for i,p in enumerate(opt) if p in s) for s in panels]

# Independent scalar replay of the 65,536 rows, in ordinary Python integers.
masks = [sum(1<<opt.index(p) for p in s) for s in clauses if len(s)>1]
small = [n for n in range(65536) if n.bit_count()<=9 and all(n&m for m in masks)]
check(sorted(winning)==small and all(n.bit_count()==9 for n in small))
# Check the exact word arithmetic used in the Lean statement as well.
unit = ((1 << (6*65536))-1)//63
columns = {p:unit for p in forced}
for i,p in enumerate(opt):
    run = 6*(1<<i)
    columns[p] = (unit//((1<<run)+1))<<run
feasible = unit
for s in clauses:
    flag = 0
    for p in s:
        flag |= columns[p]
    feasible &= flag
sizes = sum(columns.values())
def ge(k):
    return unit & ((sizes + (32-k)*unit)>>5)
check((feasible & (unit-ge(13)))==0)
check((feasible & ge(13) & (unit-ge(14)))==sum(1<<(6*n) for n in winning))

parts = ['''import Std

/- Paper XX, R07. Finite certificate on the 81 fixed minimal supports.
   Source DOI 10.5281/zenodo.25672177. See build_bounds.py for data binding.
   Each singleton requires its own prime. With these four fixed, the other
   16 choices index 65,536 rows. Row m is the base-64 digit at place m,
   counting from the least significant. Each flag digit is either 0 or 1.
   These are closed equalities on encoded tables. The interpretation of the
   encoding, CSV reduction, and arithmetic of curves are outside the proof. -/
namespace PaperXXBounds
set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

-- In base 64, units is a string of 65,536 digits equal to one.
def units : Nat := ((1 <<< (6 * 65536)) - 1) / 63

-- Alternating blocks of 2^i zeros and 2^i ones, low digit first.
def column (i : Nat) : Nat :=
  let run : Nat := 6 * (1 <<< i)
  (units / ((1 <<< run) + 1)) <<< run

''']
for p in pool:
    parts.append('def p%d : Nat := %s\n' % (p, 'units' if p in forced else 'column '+str(opt.index(p))))
parts.append('''
-- An OR for every support, then AND across all 81. The first four
-- conjuncts display the forced singleton choices explicitly.
def feasible : Nat :=
''')
parts.append('  '+' &&&\n  '.join('('+' ||| '.join('p'+str(p) for p in sorted(s))+')' for s in clauses)+'\n')
parts.append('''
-- Each digit counts chosen positions, including the four required
-- ones. The largest digit is 20, so no carry can cross a digit boundary.
def sizes : Nat :=
  ''')
parts.append(' +\n  '.join(' + '.join('p'+str(p) for p in pool[j:j+5]) for j in range(0,20,5))+'\n')
parts.append('''
-- For k = 13 or 14, adding 32-k gives a digit below 64, whose
-- 32-bit is set precisely for sizes at least k. Retain only that bit.
def atLeast (k : Nat) : Nat := units &&& ((sizes + (32-k) * units) >>> 5)

-- Row numbers in the exact order of the 28 poster rings.
def posterRows : List Nat :=
  [''')
parts.append(',\n   '.join(', '.join(str(v) for v in winning[j:j+7]) for j in range(0,28,7))+']\n')
parts.append('''
def listed : Nat :=
  posterRows.foldl (fun a m => a ||| ((1 : Nat) <<< (6*m))) 0

theorem noSmaller : (feasible &&& (units - atLeast 13)) = 0 := by decide

theorem exactThirteen :
    (feasible &&& atLeast 13 &&& (units - atLeast 14)) = listed := by decide

theorem rowCount : posterRows.length = 28 := by decide

theorem rowsDistinct : posterRows.Nodup := by decide

theorem rowsInRange : posterRows.all (fun m => decide (m < 65536)) = true := by decide

#print axioms noSmaller
#print axioms exactThirteen
#print axioms rowCount
#print axioms rowsDistinct
#print axioms rowsInRange

end PaperXXBounds
''')
out = Path(__file__).with_name('Bounds.lean')
text = ''.join(parts).encode()
if '--check' in sys.argv:
    check(out.read_bytes()==text)
else:
    out.write_bytes(text)
print('R07 source bound, 2,951 supports reduced to 81. Python scalar and packed tables agree, 0 below 13 and 28 at 13.')
print('Bounds.lean SHA-256',sha256(text).hexdigest())
