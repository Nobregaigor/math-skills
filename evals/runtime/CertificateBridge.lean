import Std

set_option autoImplicit false

namespace CertificateBridge

def accepts (a b x : Int) : Bool := decide (a * x = b)

theorem accepts_iff (a b x : Int) : accepts a b x = true ↔ a * x = b := by
  simp [accepts]

theorem accepted_sound (a b x : Int) (h : accepts a b x = true) : a * x = b :=
  (accepts_iff a b x).mp h

#guard accepts 2 6 3 = true
#guard accepts 2 8 3 = false

end CertificateBridge

def main (args : List String) : IO UInt32 := do
  match args with
  | [a, b, x] =>
    match a.toInt?, b.toInt?, x.toInt? with
    | some a, some b, some x =>
      let accepted := CertificateBridge.accepts a b x
      IO.println (if accepted then "accepted" else "rejected")
      return if accepted then 0 else 1
    | _, _, _ =>
      IO.eprintln "malformed integer"
      return 2
  | _ =>
    IO.eprintln "expected coefficient, target, candidate"
    return 2
