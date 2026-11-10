import Std

theorem gcd_bezout : Nat.gcd 8 14 = 2 ∧
    (2 : Int) = 2 * 8 - 1 * 14 := by decide

theorem period_certificate : Nat.lcm 8 14 = 56 := by decide

theorem reduced_crt (k : Int) :
    (2 + 8 * k) % 14 = 8 ↔ k % 7 = 6 := by omega

theorem parameter_unique (t u : Int) :
    50 + 56 * t = 50 + 56 * u ↔ t = u := by omega

theorem crt_all (x : Int) :
    (x % 8 = 2 ∧ x % 14 = 8) ↔ ∃ t : Int, x = 50 + 56 * t := by
  constructor
  · intro h
    refine ⟨(x - 50) / 56, ?_⟩
    omega
  · rintro ⟨t, rfl⟩
    omega

theorem crt_incompatible (x : Int) : ¬ (x % 8 = 2 ∧ x % 14 = 9) := by
  omega

-- Most-significant-bit first, with one square for every bit.
def step (a m r : Nat) (b : Bool) : Nat :=
  if b then (r * r * a) % m else (r * r) % m

def nextPrefix (p : Nat) (b : Bool) : Nat := 2 * p + if b then 1 else 0

def run (a m : Nat) : List Bool → Nat → Nat
  | [], r => r
  | b :: bs, r => run a m bs (step a m r b)

def value : List Bool → Nat → Nat
  | [], p => p
  | b :: bs, p => value bs (nextPrefix p b)

theorem step_invariant (a m r p : Nat) (b : Bool)
    (h : r = a ^ p % m) : step a m r b = a ^ (nextPrefix p b) % m := by
  subst r
  cases b <;> simp [step, nextPrefix, Nat.pow_add, Nat.pow_mul,
    Nat.mul_mod, Nat.pow_two, Nat.mul_comm]

theorem run_invariant (a m : Nat) (bs : List Bool) (r p : Nat)
    (h : r = a ^ p % m) : run a m bs r = a ^ (value bs p) % m := by
  induction bs generalizing r p with
  | nil => exact h
  | cons b bs ih => exact ih _ _ (step_invariant a m r p b h)

theorem run_correct (a m : Nat) (hm : 1 < m) (bs : List Bool) :
    run a m bs 1 = a ^ (value bs 0) % m := by
  apply run_invariant
  simp [Nat.mod_eq_of_lt hm]

def bits : List Bool := [true, false, true, true, true]

theorem binary_input : value bits 0 = 23 := by decide
theorem binary_output : run 7 31 bits 1 = 10 := by decide
theorem power_result : 7 ^ 23 % 31 = (10 : Nat) := by decide

theorem checked_trace :
    step 7 31 1 true = 7 ∧ step 7 31 7 false = 18 ∧
    step 7 31 18 true = 5 ∧ step 7 31 5 true = 20 ∧
    step 7 31 20 true = 10 := by decide

def operations : List Bool → Nat
  | [] => 0
  | b :: bs => 1 + (if b then 1 else 0) + operations bs

theorem operation_bound (bs : List Bool) : operations bs ≤ 2 * bs.length := by
  induction bs with
  | nil => simp [operations]
  | cons b bs ih => cases b <;> simp_all [operations] <;> omega

theorem exact_cost : bits.length = 5 ∧ operations bits = 9 := by decide

-- A symbolic charge per modular multiplication, independent of a bit machine.
theorem charged_cost_bound (bs : List Bool) (charge : Nat) :
    operations bs * charge ≤ (2 * bs.length) * charge :=
  Nat.mul_le_mul_right charge (operation_bound bs)

#print axioms crt_all
#print axioms crt_incompatible
#print axioms step_invariant
#print axioms run_invariant
#print axioms operation_bound
#print axioms gcd_bezout
#print axioms period_certificate
#print axioms reduced_crt
#print axioms parameter_unique
#print axioms run_correct
#print axioms binary_input
#print axioms binary_output
#print axioms power_result
#print axioms checked_trace
#print axioms exact_cost
#print axioms charged_cost_bound
