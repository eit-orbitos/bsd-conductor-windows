"""Bind the Paper XX poster data to the public R07 supplement. Python 3.10+."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile
from collections import Counter, defaultdict
import argparse, csv, io, json

SUPP = '69c360a48db97ea866d558f5033ce7dedd5219ab55276d25a22e07512cbee18e'
POSTER = '08c37c9591db1cc79c46e95972cc84c745c7b9bfb828d53053f5f32072bebd3f'
DOI = '10.5281/zenodo.25672177'
if not __debug__:
    raise SystemExit('Use Python without -O.')


def read_zip(path, pin, size):
    raw = Path(path).read_bytes()
    assert sha256(raw).hexdigest() == pin, f'SHA-256 mismatch: {path}'
    with ZipFile(io.BytesIO(raw)) as z:
        checks = z.read('SHA256SUMS').decode().splitlines()
        items = {name: h for h, name in (s.split('  ', 1) for s in checks)}
        assert len(items) == len(checks) == size
        assert sorted(z.namelist()) == sorted([*items, 'SHA256SUMS'])
        data = {key: z.read(key) for key in items}
        assert all(sha256(data[k]).hexdigest() == items[k] for k in items)
    print(f'Source {Path(path).name} SHA-256 {pin} and {size} file checks match')
    return data


def read_data(archive, poster):
    data = read_zip(archive, SUPP, 36)
    common = json.loads(data['results/common.json'])['250000000000']
    rows = json.loads(data['results/panels.json'])
    pool = common['union']
    assert pool == [5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79]
    assert len(rows) == len(set(map(tuple, rows))) == 28
    assert all(sorted(set(r)) == r and set(r) <= set(pool) and len(r) == 13 for r in rows)
    counts = [sum(p in r for r in rows) for p in pool]
    assert sum(counts) == 364
    gold = [p for p, n in zip(pool, counts) if n == len(rows)]
    assert gold == [17,37,47,79] == common['intersection'] == common['required']
    if poster:
        art = read_zip(poster, POSTER, 7)
        view = json.loads(art['Paper_XX_Hologram.html'].decode().split('const data=', 1)[1].split(';', 1)[0])
        assert (view['doi'], view['zipSHA']) == (DOI, SUPP)
        assert [view[k] for k in ('sets','primes','freq','always')] == [rows,pool,counts,gold]
        def table(name):
            return list(csv.reader(io.StringIO(art[name].decode())))[1:]
        assert [list(map(int, r)) for r in table('prime_sets.csv')] == [[i, *r] for i, r in enumerate(rows, 1)]
        assert [list(map(int,r)) for r in table('prime_frequency.csv')] == [
            [p,n,28,int(p in gold)] for p,n in zip(pool,counts)]
        print('Poster HTML and both CSV tables match the R07 data')
    models = json.loads(data['analysis/models.json'])
    masks = {(m['model'], i) for m in models for i in range(1, 2**m['d'])}
    support = defaultdict(set)
    for r in csv.DictReader(io.StringIO(data['analysis/coverage.csv'].decode())):
        for i in filter(None, r['excluded'].split(':')):
            support[r['model'], int(i)].add(int(r['p']))
    assert len(models) == 145 and len(masks) == 2951 and set(support) == masks
    subsets = set(map(frozenset, support.values()))
    small = []
    for s in sorted(subsets, key=lambda a: (len(a), sorted(a))):
        if not any(t <= s for t in small):
            small.append(s)
    assert len(subsets) == 2822 and len(small) == 81
    assert all(any(t <= s for t in small) for s in subsets)
    assert all(set(row) & s for row in rows for s in subsets)
    print('145 models, 2951 supports, 2822 distinct, 81 inclusion-minimal')
    # A separate ordinary Python recount, outside the Lean proof.
    bit = {p:1 << i for i,p in enumerate(pool)}
    encode = lambda r: sum(bit[p] for p in r)
    tests = list(map(encode, small))
    histogram = Counter()
    winners = set()
    for subset in range(1 << len(pool)):
        if all(subset & test for test in tests):
            n = subset.bit_count()
            histogram[n] += 1
            if n == 13:
                winners.add(subset)
    assert histogram == {int(k):v for k,v in common['feasible_by_size'].items()}
    assert min(histogram) == 13 and winners == set(map(encode, rows))
    print('Python only: all 1048576 subsets tested, minimum 13, exactly 28 winners')
    return pool, rows, counts, list(map(sorted, small))


def lean(pool, rows, counts, supports):
    fmt = lambda x: json.dumps(x, separators=(',', ',')).replace('],[', '],\n   [')
    return f"""-- Paper XX R07, finite data certificate for the holographic poster.
-- Source DOI {DOI}
-- Supplement SHA-256 {SUPP}
-- Input binding, support reduction and exhaustive minimum search are separate
-- Python checks. Only the finite statements below are proved here.
import Init
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

namespace PaperXX

def pool : List Nat := {fmt(pool)}

def rings : List (List Nat) :=
  {fmt(rows)}

def supports : List (List Nat) :=
  {fmt(supports)}

def hasValue (p : Nat) (row : List Nat) : Bool :=
  row.any (fun x => x == p)

def increasing : List Nat → Bool
  | [] => true
  | x :: xs => xs.all (fun y => decide (x < y)) && increasing xs

def distinctRows : List (List Nat) → Bool
  | [] => true
  | x :: xs => xs.all (fun y => !(x == y)) && distinctRows xs

def validRow (row : List Nat) : Bool :=
  (row.length == 13) && increasing row && row.all (fun p => hasValue p pool)

def frequency (p : Nat) : Nat :=
  (rings.filter (fun row => hasValue p row)).length

def hitsAll (row : List Nat) : Bool :=
  supports.all (fun s => s.any (fun p => hasValue p row))

theorem pool_size : pool.length = 20 := rfl
theorem pool_order : increasing pool = true := rfl
theorem ring_count : rings.length = 28 := rfl
-- Each row is strictly increasing, so unequal lists encode unequal sets.
theorem valid_rows : rings.all validRow = true := rfl
theorem distinct_rings : distinctRows rings = true := rfl
theorem total_lights : (rings.foldr (fun row n => row.length + n) 0) = 364 := rfl
theorem frequencies : pool.map frequency = {fmt(counts)} := rfl
theorem frequency_41 : frequency 41 = 1 := rfl
theorem frequency_61 : frequency 61 = 27 := rfl
theorem gold_strands :
    pool.filter (fun p => rings.all (fun row => hasValue p row)) =
    [17,37,47,79] := rfl
theorem support_count : supports.length = 81 := rfl
theorem singleton_supports :
    supports.filter (fun s => s.length == 1) = [[17],[37],[47],[79]] := rfl
theorem all_rings_cover : rings.all hitsAll = true := rfl

#print axioms pool_size
#print axioms pool_order
#print axioms ring_count
#print axioms valid_rows
#print axioms distinct_rings
#print axioms total_lights
#print axioms frequencies
#print axioms frequency_41
#print axioms frequency_61
#print axioms gold_strands
#print axioms support_count
#print axioms singleton_supports
#print axioms all_rings_cover

end PaperXX
"""


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('supplement', type=Path)
    parser.add_argument('--poster', type=Path)
    parser.add_argument('--check', action='store_true', help='Check existing Poster.lean instead of writing')
    args = parser.parse_args()
    src = lean(*read_data(args.supplement, args.poster)).encode()
    path = Path(__file__).with_name('Poster.lean')
    if args.check:
        assert path.read_bytes() == src, 'Poster.lean does not match source data'
    else:
        path.write_bytes(src)
    print('Poster.lean SHA-256', sha256(src).hexdigest())
