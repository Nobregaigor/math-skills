# Fidelity and examples

Use this when deciding whether a plain statement still says what the math says.

## What must survive simplification

Keep these from the [shared contract](../../math-solve/references/contract.md):

- **Objects:** what kind of thing the claim is about (whole numbers, not all
  numbers; a connected graph, not any graph).
- **Assumptions:** every condition. A dropped condition makes a new, usually
  false, claim.
- **Quantifiers and order:** "for every x there is a y" is not "there is one y
  for every x". Say which, with a tiny example if needed.
- **Output:** exists, is unique, is the best, is approximately best, or is
  impossible.
- **Certainty:** proved, tested, checked by a tool, or conjectured. Never
  upgrade it.

## Safe and unsafe moves

| Move | Safe? |
| --- | --- |
| Replace a symbol with its meaning in words, using one plain name for it throughout | Safe, and preferred |
| Replace a symbol with a word that means something else, or drop it with its condition (for example, `x > 0` becomes "x is a number") | Unsafe |
| Replace a technical term with a defined plain term, used the same way every time | Safe |
| Show one worked example of a general claim | Safe, if you say it is one example and not the proof |
| Skip a routine step and say you skipped it | Safe |
| Turn "for all" into "usually" or "typically" | Unsafe: changes the claim |
| Drop a hypothesis because it seems minor | Unsafe |
| Say "proves" when the source tested cases or ran a solver | Unsafe: upgrades certainty |
| Say "no solution exists" when only a search found none | Unsafe: say what was searched |
| Use an analogy as the reason it is true | Unsafe |
| Round a number without saying so | Unsafe |
| Swap "chance of A given B" for "chance of B given A" (for example, test accuracy read as the chance you have the condition) | Unsafe: often a very different number |
| Give a relative change ("twice the risk") without the base rate | Unsafe: say both, as counts out of a fixed group when possible |
| Restate a percentage as a count ("8 in 100") | Safe, and preferred for chances |

## Analogies

Pick one only if its structure matches the math in the part you use it for.
State it, then say where it breaks. Example for "a function is continuous":
"You can draw it without lifting your pen. This picture fits curves on a
line. It fails for strange functions that have no picture, so the exact
definition is about how close outputs stay when inputs are close."

## Before and after

**Source:** "For every ε > 0 there exists δ > 0 such that |x − a| < δ implies
|f(x) − f(a)| < ε."

- Weak and wrong: "f changes a little when x changes a little."
  This hides that the size of the allowed change can be chosen as small as you
  wish, and that δ may depend on ε and on the point a.
- Faithful, symbols turned into words: "You pick how close you want the outputs to be. Then I can always
  find how close the inputs must be to guarantee that. The answer to 'how
  close' may depend on how close you asked and on which input you start
  from."

**Source:** a computer search over all inputs up to 10^6 found no counterexample.

- Wrong: "This is always true."
- Faithful: "We tested every case up to one million and found no failure. That
  is strong evidence but not a proof. A failure could still exist beyond it."

**Source:** a proof that a greedy algorithm is optimal when costs are positive.

- Faithful pitch begins with the condition: "If every cost is positive, this
  simple strategy gives the best possible total. With negative costs it can
  fail, as in this small example: ..." Then give a checked example.
