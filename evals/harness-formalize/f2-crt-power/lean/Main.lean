import Std

namespace Answer

theorem gcd_certificate : Nat.gcd 8 14 = 2 ∧
    (2 : Int) * 8 - 14 = 2 := by decide

theorem crt_all (x : Int) :
    (x % 8 = 2 ∧ x % 14 = 8) ↔ ∃ k : Int, x = 50 + 56*k := by
  constructor
  · intro h
    have hm : x % 56 = 50 := by omega
    exact ⟨x / 56, by omega⟩
  · rintro ⟨k, rfl⟩
    omega

theorem crt_unique (k l : Int) (h : 50 + 56*k = 50 + 56*l) : k = l := by omega

theorem crt_changed (x : Int) : ¬ (x % 8 = 2 ∧ x % 14 = 9) := by omega

theorem bezout_construction (t : Int) :
    (2 + 8*t) % 14 = 8 ↔ ∃ j : Int, t = 6 + 7*j := by
  constructor
  · intro h
    exact ⟨t / 7, by omega⟩
  · rintro ⟨j, rfl⟩
    omega

-- Bits are stored least significant first.
def bit (b : Bool) : Nat := if b then 1 else 0

def value : List Bool → Nat
  | [] => 0
  | b :: bs => bit b + 2 * value bs

def run (m r b : Nat) : List Bool → Nat
  | [] => r % m
  | d :: ds => run m (if d then (r*b)%m else r) ((b*b)%m) ds

theorem even_step (m r b q : Nat) :
    (r * ((b*b)%m)^q)%m = (r*b^(2*q))%m := by
  rw [Nat.mul_mod, Nat.pow_mod ((b*b)%m), Nat.mod_mod]
  rw [← Nat.pow_mod (b*b), ← Nat.mul_mod]
  simp [Nat.pow_mul, Nat.pow_succ]

theorem odd_step (m r b q : Nat) :
    (((r*b)%m) * ((b*b)%m)^q)%m = (r*b^(1+2*q))%m := by
  rw [Nat.mod_mul_mod, even_step]
  simp [Nat.pow_add, Nat.mul_assoc]

-- General invariant: the accumulator times base to the remaining exponent.
theorem run_invariant (m r b : Nat) (ds : List Bool) :
    run m r b ds = (r * b ^ value ds)%m := by
  induction ds generalizing r b with
  | nil => simp [run, value]
  | cons d ds ih =>
    cases d <;> simp only [run, value, bit, Bool.false_eq_true,
      ↓reduceIte, Nat.zero_add] <;> rw [ih]
    · exact even_step m r b (value ds)
    · exact odd_step m r b (value ds)

def ones : List Bool → Nat
  | [] => 0
  | d :: ds => bit d + ones ds

-- Each iteration squares once and multiplies the accumulator iff its bit is 1.
def operations : List Bool → Nat
  | [] => 0
  | d :: ds => 1 + bit d + operations ds

theorem operation_count (ds : List Bool) :
    operations ds = ds.length + ones ds := by
  induction ds with
  | nil => rfl
  | cons d ds ih => simp [operations, ones, ih]; omega

theorem operation_bound (ds : List Bool) : operations ds ≤ 2 * ds.length := by
  induction ds with
  | nil => decide
  | cons d ds ih => cases d <;> simp_all [operations, bit] <;> omega

-- This is an abstract cost model: at most n² units per modular multiplication.
theorem modeled_bit_cost (ds : List Bool) (n : Nat) :
    operations ds * (n*n) ≤ (2 * ds.length) * (n*n) :=
  Nat.mul_le_mul_right (n*n) (operation_bound ds)

theorem binary_length_bounds (pre : List Bool) :
    2 ^ pre.length ≤ value (pre ++ [true]) ∧
    value (pre ++ [true]) < 2 ^ (pre.length + 1) := by
  induction pre with
  | nil => decide
  | cons d ds ih =>
    cases d <;> simp_all [value, bit, Nat.pow_succ] <;> omega

-- The recursive call consumes one bit, so list length is a termination measure.
theorem termination_measure (d : Bool) (ds : List Bool) :
    ds.length < (d :: ds).length := by simp

def bits23 : List Bool := [true, true, true, false, true]

theorem binary_input : value bits23 = 23 := by decide

theorem trace :
    (7*7)%31 = 18 ∧ (18*18)%31 = 14 ∧
    (14*14)%31 = 10 ∧ (10*10)%31 = 7 ∧ (7*7)%31 = 18 ∧
    (1*7)%31 = 7 ∧ (7*18)%31 = 2 ∧
    (2*14)%31 = 28 ∧ (28*7)%31 = 10 := by decide

theorem binary_result : run 31 1 7 bits23 = 10 := by decide

theorem power_result : 7^23 % 31 = (10 : Nat) := by
  have h := run_invariant 31 1 7 bits23
  calc
    7^23 % 31 = run 31 1 7 bits23 := by
      simpa only [binary_input, Nat.one_mul] using h.symm
    _ = 10 := binary_result

theorem exact_cost : bits23.length = 5 ∧ ones bits23 = 4 ∧
    operations bits23 = 9 := by decide

#print axioms crt_all
#print axioms crt_changed
#print axioms run_invariant
#print axioms power_result
#print axioms operation_count
#print axioms operation_bound
#print axioms modeled_bit_cost
end Answer
