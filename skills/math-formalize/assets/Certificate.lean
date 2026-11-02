import Std

set_option autoImplicit false

namespace MathSkills.LinearCertificate

structure Equation where
  leftCoefficient : Int
  rightCoefficient : Int
  target : Int

structure Candidate where
  leftValue : Int
  rightValue : Int

abbrev Satisfies (equation : Equation) (candidate : Candidate) : Prop :=
  equation.leftCoefficient * candidate.leftValue +
    equation.rightCoefficient * candidate.rightValue = equation.target

def accepts (equation : Equation) (candidate : Candidate) : Bool :=
  decide (Satisfies equation candidate)

theorem accepts_iff (equation : Equation) (candidate : Candidate) :
    accepts equation candidate = true ↔ Satisfies equation candidate := by
  simp [accepts]

theorem accepted_witness (equation : Equation) (candidate : Candidate)
    (accepted : accepts equation candidate = true) :
    ∃ leftValue rightValue : Int,
      equation.leftCoefficient * leftValue +
        equation.rightCoefficient * rightValue = equation.target := by
  exact ⟨candidate.leftValue, candidate.rightValue,
    (accepts_iff equation candidate).mp accepted⟩

def sampleEquation : Equation := ⟨3, 5, 1⟩

#guard accepts sampleEquation ⟨2, -1⟩ = true
#guard accepts sampleEquation ⟨2, 1⟩ = false
#guard accepts ⟨0, 0, 0⟩ ⟨-7, 12⟩ = true
#guard accepts ⟨0, 0, 1⟩ ⟨-7, 12⟩ = false

example : ∃ x y : Int, 3 * x + 5 * y = 1 := by
  exact accepted_witness sampleEquation ⟨2, -1⟩ (by decide)

#print axioms accepts_iff
#print axioms accepted_witness

end MathSkills.LinearCertificate
