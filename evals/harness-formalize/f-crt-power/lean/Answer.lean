import Std

namespace Answer

theorem gcd_certificate : Nat.gcd 8 14 = 2 ∧
    (2 : Int) * 8 - 14 = 2 := by decide

theorem crt_all (x : Int) :
    (x % 8 = 2 ∧ x % 14 = 8) ↔ ∃ k : Int, x = 50 + 56 * k := by
  constructor
  · intro h
    refine ⟨x / 56, ?_⟩
    omega
  · rintro ⟨k, hk⟩
    omega

theorem crt_unique (j k : Int) :
    50 + 56 * j = 50 + 56 * k ↔ j = k := by omega

theorem crt_changed (x : Int) : ¬ (x % 8 = 2 ∧ x % 14 = 9) := by
  omega

-- State is (accumulator, current base, remaining exponent).
abbrev State := Nat × Nat × Nat

def step (s : State) : State :=
  let (r, b, e) := s
  (if e % 2 = 1 then r * b % 31 else r, b * b % 31, e / 2)

def invariant (s : State) : Prop :=
  (s.1 * s.2.1 ^ s.2.2) % 31 = 7 ^ 23 % 31

instance (s : State) : Decidable (invariant s) :=
  inferInstanceAs (Decidable ((s.1 * s.2.1 ^ s.2.2) % 31 = 7 ^ 23 % 31))

def trace : List State :=
  [(1,7,23), (7,18,11), (2,14,5), (28,10,2), (28,7,1), (10,18,0)]

theorem trace_steps :
    step (1,7,23) = (7,18,11) ∧
    step (7,18,11) = (2,14,5) ∧
    step (2,14,5) = (28,10,2) ∧
    step (28,10,2) = (28,7,1) ∧
    step (28,7,1) = (10,18,0) := by decide

theorem trace_invariant : trace.all (fun s => decide (invariant s)) = true := by
  decide

theorem power_result : (7 : Nat) ^ 23 % 31 = 10 := by decide

#print axioms gcd_certificate
#print axioms crt_all
#print axioms crt_unique
#print axioms crt_changed
#print axioms trace_steps
#print axioms trace_invariant
#print axioms power_result

end Answer
