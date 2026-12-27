-- Paper XX R07, finite data certificate for the holographic poster.
-- Source DOI 10.5281/zenodo.25672177
-- Supplement SHA-256 69c360a48db97ea866d558f5033ce7dedd5219ab55276d25a22e07512cbee18e
-- Input binding, support reduction and exhaustive minimum search are separate
-- Python checks. Only the finite statements below are proved here.
import Init
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

namespace PaperXX

def pool : List Nat := [5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79]

def rings : List (List Nat) :=
  [[5,7,11,17,23,37,47,53,59,61,71,73,79],
   [5,7,13,17,19,31,37,43,47,59,61,73,79],
   [5,7,13,17,19,31,37,47,59,61,71,73,79],
   [5,7,17,19,23,37,47,53,59,61,71,73,79],
   [5,7,17,19,29,37,47,53,59,61,71,73,79],
   [5,7,17,19,31,37,47,53,59,61,71,73,79],
   [5,7,17,19,37,47,53,59,61,67,71,73,79],
   [5,7,17,23,29,37,47,53,59,61,71,73,79],
   [5,7,17,23,31,37,47,53,59,61,71,73,79],
   [5,7,17,23,37,47,53,59,61,67,71,73,79],
   [5,11,13,17,19,29,31,37,43,47,61,67,79],
   [5,11,13,17,19,37,43,47,53,61,67,73,79],
   [5,11,17,19,37,43,47,53,61,67,71,73,79],
   [5,13,17,19,29,31,37,43,47,59,61,67,79],
   [5,13,17,19,37,43,47,53,59,61,67,73,79],
   [7,11,17,23,29,37,47,53,59,61,67,71,79],
   [7,11,17,23,37,43,47,53,61,67,71,73,79],
   [7,13,17,19,29,31,37,43,47,59,61,67,79],
   [7,13,17,19,29,31,37,47,59,61,67,71,79],
   [7,13,17,19,31,37,43,47,59,61,67,73,79],
   [7,13,17,19,31,37,47,59,61,67,71,73,79],
   [7,13,17,23,29,31,37,47,59,61,67,71,79],
   [7,17,19,29,31,37,41,47,59,67,71,73,79],
   [7,17,19,29,37,47,53,59,61,67,71,73,79],
   [7,17,19,31,37,47,53,59,61,67,71,73,79],
   [7,17,23,29,37,47,53,59,61,67,71,73,79],
   [7,17,23,31,37,47,53,59,61,67,71,73,79],
   [7,17,23,37,43,47,53,59,61,67,71,73,79]]

def supports : List (List Nat) :=
  [[17],
   [37],
   [47],
   [79],
   [5,7],
   [5,67],
   [7,43],
   [11,59],
   [13,71],
   [19,23],
   [29,61],
   [29,73],
   [31,53],
   [43,71],
   [61,73],
   [5,19,71],
   [5,59,73],
   [7,19,41],
   [7,19,73],
   [7,61,71],
   [11,13,73],
   [11,41,61],
   [13,29,53],
   [13,53,67],
   [19,31,61],
   [19,53,59],
   [19,59,61],
   [19,67,71],
   [29,43,59],
   [31,43,59],
   [31,59,67],
   [5,13,23,59],
   [5,19,29,53],
   [5,29,31,43],
   [5,29,59,71],
   [5,31,41,61],
   [5,41,53,61],
   [7,11,13,67],
   [7,13,23,73],
   [7,13,61,67],
   [7,23,29,53],
   [7,23,41,67],
   [7,31,59,73],
   [7,31,71,73],
   [7,41,59,61],
   [11,23,67,73],
   [13,23,43,59],
   [13,23,53,59],
   [13,43,67,73],
   [19,41,67,73],
   [19,43,53,67],
   [23,31,43,73],
   [23,53,59,67],
   [23,59,61,71],
   [31,59,71,73],
   [41,61,67,71],
   [53,59,67,73],
   [5,11,23,29,31],
   [5,11,31,61,71],
   [5,13,41,43,53],
   [5,23,31,43,61],
   [5,23,31,71,73],
   [5,41,43,53,59],
   [7,11,13,31,41],
   [7,41,53,67,71],
   [11,13,19,43,61],
   [11,13,23,31,61],
   [11,13,31,43,61],
   [11,19,29,31,67],
   [11,19,29,31,71],
   [11,23,29,31,67],
   [11,31,41,43,73],
   [11,43,53,61,67],
   [13,19,59,67,73],
   [13,23,59,67,73],
   [19,41,53,61,71],
   [23,31,41,43,61],
   [23,31,41,67,71],
   [7,11,31,41,67,71],
   [13,23,29,31,41,67],
   [13,23,31,41,61,67]]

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
theorem frequencies : pool.map frequency = [15,23,6,11,28,18,11,11,14,28,1,10,28,18,24,27,20,21,22,28] := rfl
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
