import Std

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

def p5 : Nat := column 0
def p7 : Nat := column 1
def p11 : Nat := column 2
def p13 : Nat := column 3
def p17 : Nat := units
def p19 : Nat := column 4
def p23 : Nat := column 5
def p29 : Nat := column 6
def p31 : Nat := column 7
def p37 : Nat := units
def p41 : Nat := column 8
def p43 : Nat := column 9
def p47 : Nat := units
def p53 : Nat := column 10
def p59 : Nat := column 11
def p61 : Nat := column 12
def p67 : Nat := column 13
def p71 : Nat := column 14
def p73 : Nat := column 15
def p79 : Nat := units

-- An OR for every support, then AND across all 81. The first four
-- conjuncts display the forced singleton choices explicitly.
def feasible : Nat :=
  (p17) &&&
  (p37) &&&
  (p47) &&&
  (p79) &&&
  (p5 ||| p7) &&&
  (p5 ||| p67) &&&
  (p7 ||| p43) &&&
  (p11 ||| p59) &&&
  (p13 ||| p71) &&&
  (p19 ||| p23) &&&
  (p29 ||| p61) &&&
  (p29 ||| p73) &&&
  (p31 ||| p53) &&&
  (p43 ||| p71) &&&
  (p61 ||| p73) &&&
  (p5 ||| p19 ||| p71) &&&
  (p5 ||| p59 ||| p73) &&&
  (p7 ||| p19 ||| p41) &&&
  (p7 ||| p19 ||| p73) &&&
  (p7 ||| p61 ||| p71) &&&
  (p11 ||| p13 ||| p73) &&&
  (p11 ||| p41 ||| p61) &&&
  (p13 ||| p29 ||| p53) &&&
  (p13 ||| p53 ||| p67) &&&
  (p19 ||| p31 ||| p61) &&&
  (p19 ||| p53 ||| p59) &&&
  (p19 ||| p59 ||| p61) &&&
  (p19 ||| p67 ||| p71) &&&
  (p29 ||| p43 ||| p59) &&&
  (p31 ||| p43 ||| p59) &&&
  (p31 ||| p59 ||| p67) &&&
  (p5 ||| p13 ||| p23 ||| p59) &&&
  (p5 ||| p19 ||| p29 ||| p53) &&&
  (p5 ||| p29 ||| p31 ||| p43) &&&
  (p5 ||| p29 ||| p59 ||| p71) &&&
  (p5 ||| p31 ||| p41 ||| p61) &&&
  (p5 ||| p41 ||| p53 ||| p61) &&&
  (p7 ||| p11 ||| p13 ||| p67) &&&
  (p7 ||| p13 ||| p23 ||| p73) &&&
  (p7 ||| p13 ||| p61 ||| p67) &&&
  (p7 ||| p23 ||| p29 ||| p53) &&&
  (p7 ||| p23 ||| p41 ||| p67) &&&
  (p7 ||| p31 ||| p59 ||| p73) &&&
  (p7 ||| p31 ||| p71 ||| p73) &&&
  (p7 ||| p41 ||| p59 ||| p61) &&&
  (p11 ||| p23 ||| p67 ||| p73) &&&
  (p13 ||| p23 ||| p43 ||| p59) &&&
  (p13 ||| p23 ||| p53 ||| p59) &&&
  (p13 ||| p43 ||| p67 ||| p73) &&&
  (p19 ||| p41 ||| p67 ||| p73) &&&
  (p19 ||| p43 ||| p53 ||| p67) &&&
  (p23 ||| p31 ||| p43 ||| p73) &&&
  (p23 ||| p53 ||| p59 ||| p67) &&&
  (p23 ||| p59 ||| p61 ||| p71) &&&
  (p31 ||| p59 ||| p71 ||| p73) &&&
  (p41 ||| p61 ||| p67 ||| p71) &&&
  (p53 ||| p59 ||| p67 ||| p73) &&&
  (p5 ||| p11 ||| p23 ||| p29 ||| p31) &&&
  (p5 ||| p11 ||| p31 ||| p61 ||| p71) &&&
  (p5 ||| p13 ||| p41 ||| p43 ||| p53) &&&
  (p5 ||| p23 ||| p31 ||| p43 ||| p61) &&&
  (p5 ||| p23 ||| p31 ||| p71 ||| p73) &&&
  (p5 ||| p41 ||| p43 ||| p53 ||| p59) &&&
  (p7 ||| p11 ||| p13 ||| p31 ||| p41) &&&
  (p7 ||| p41 ||| p53 ||| p67 ||| p71) &&&
  (p11 ||| p13 ||| p19 ||| p43 ||| p61) &&&
  (p11 ||| p13 ||| p23 ||| p31 ||| p61) &&&
  (p11 ||| p13 ||| p31 ||| p43 ||| p61) &&&
  (p11 ||| p19 ||| p29 ||| p31 ||| p67) &&&
  (p11 ||| p19 ||| p29 ||| p31 ||| p71) &&&
  (p11 ||| p23 ||| p29 ||| p31 ||| p67) &&&
  (p11 ||| p31 ||| p41 ||| p43 ||| p73) &&&
  (p11 ||| p43 ||| p53 ||| p61 ||| p67) &&&
  (p13 ||| p19 ||| p59 ||| p67 ||| p73) &&&
  (p13 ||| p23 ||| p59 ||| p67 ||| p73) &&&
  (p19 ||| p41 ||| p53 ||| p61 ||| p71) &&&
  (p23 ||| p31 ||| p41 ||| p43 ||| p61) &&&
  (p23 ||| p31 ||| p41 ||| p67 ||| p71) &&&
  (p7 ||| p11 ||| p31 ||| p41 ||| p67 ||| p71) &&&
  (p13 ||| p23 ||| p29 ||| p31 ||| p41 ||| p67) &&&
  (p13 ||| p23 ||| p31 ||| p41 ||| p61 ||| p67)

-- Each digit counts chosen positions, including the four required
-- ones. The largest digit is 20, so no carry can cross a digit boundary.
def sizes : Nat :=
  p5 + p7 + p11 + p13 + p17 +
  p19 + p23 + p29 + p31 + p37 +
  p41 + p43 + p47 + p53 + p59 +
  p61 + p67 + p71 + p73 + p79

-- For k = 13 or 14, adding 32-k gives a digit below 64, whose
-- 32-bit is set precisely for sizes at least k. Retain only that bit.
def atLeast (k : Nat) : Nat := units &&& ((sizes + (32-k) * units) >>> 5)

-- Row numbers in the exact order of the 28 poster rings.
def posterRows : List Nat :=
  [56359, 39579, 55451, 56371, 56403, 56467, 64531,
   56419, 56483, 64547, 13021, 46621, 62997, 15065,
   48665, 31846, 63014, 15066, 30938, 47770, 63642,
   30954, 59858, 64594, 64658, 64610, 64674, 65058]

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
