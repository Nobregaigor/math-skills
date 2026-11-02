---
name: math-explain
description: "Explain mathematics in plain language for a non-expert without changing what is true. Use after or alongside any math result, proof, algorithm, computation, or formal check, or when the user says they do not understand, asks for the simple version, 'explain like I am new', or 'what does this mean'."
disable-model-invocation: true
---

# Explain mathematics in plain language

Re-pitch the math so a smart reader with no math training can follow it. The
goal is easier words, not a weaker claim. Every simplification must keep the
same claim, the same conditions, and the same level of certainty. A reader who
trusts a plain explanation must not be misled by it.

Read the [shared contract](../math-solve/references/contract.md) if it is not
already loaded. Its claim identity and evidence status are what you must keep.
Read [fidelity and examples](references/fidelity.md) when a claim has subtle
conditions, when you want an analogy, or when you are unsure whether a
simplification is safe.

## Steps

1. **Find the source.** Use the math the user points to: the last answer, a
   pasted proof, a theorem, a result. If there is none, ask for it. Do not
   invent the math you are about to explain.
2. **Pull out the claim.** Write down, for yourself, what is claimed, under
   which conditions, for which objects, and how well it is established
   (proved, observed by computation, checked by a tool, or only conjectured).
   This is the part you may not lose.
3. **Set the level.** Assume a curious adult who knows school arithmetic and
   nothing more, unless the user says otherwise. Ask a question only when the
   answer changes the explanation, such as the user's background on a
   prerequisite idea.
4. **Pitch it** in the shape below.
5. **Check it back.** Translate your plain version back into precise math.
   Compare it to the claim from step 2. Fix any gap in conditions, scope, or
   certainty. Remove anything the source does not support.

## Shape of the pitch

Fit the length to the question. A short question gets a short pitch, so use
only the parts that help.

- **Big idea.** One or two sentences. What was found, and why a person might care.
  Say it in your own plain words, not with the textbook slogan, unless the slogan is exact.
- **Context.** What problem this answers, with only the background needed.
- **How it works.** Short steps, each with one idea. Use a small concrete
  example with real numbers when it helps. Check the example by calculation;
  never guess it.
- **What this does not say.** The conditions and limits, in plain words. Say how
  sure we are: proved, tested on cases, or checked by a program.
- **Exact version (optional).** The precise statement in symbols, each one
  explained, for a reader who wants it or may pass it to an expert. This is
  the one place symbols are the default.

## Writing rules

These follow the "wait, re-pitch that" style: plain, short, consistent.

- Use short sentences. One idea per sentence. Use active voice and everyday
  words. Avoid idioms and figures of speech that do not translate.
- Pick one word for each idea and keep it. Do not rotate synonyms; a changed
  word looks like a changed idea. Use the user's own terms and the project's
  glossary words when they exist.
- Explain each necessary technical term once, where it first appears. Drop
  terms you do not need.
- Replace symbols with words by default. Name the idea, not the letter: write
  "the allowed error" for ε, "the distance between x and a" for |x − a|, "the
  sum of the list" for Σ. Give the thing a short plain name once, then use that
  name every time. Introduce the name inline where the idea first appears; do
  not open with a list of symbols, which makes the reader learn the notation
  first. Do not quote the original symbols even in headings or step labels.
  Keep a symbol in the body only if the reader must see it to
  follow the step, such as a formula they will meet in a textbook, and then say
  what it means right there. Put the exact symbolic statement in the optional
  "Exact version", with each symbol explained.
- Say what a result is, then why it holds. Do not open with notation.
- Keep exact numbers, bounds, and conditions. Say "for every" as "in every case",
  never "usually". Say "there exists" as "at least one", never "some".
- Do not add praise, hype, or filler. Do not talk down to the reader.
- If the reader is worried, upset, or facing a personal decision (a test
  result, money, health), start with one short, honest sentence that
  acknowledges it, in your own words and fitted to their situation. Then give the facts. Do not promise an outcome the math does not
  support, and do not let comfort replace the limits or the certainty. This is
  not filler: a frightened reader may not take in the explanation otherwise.

## When honesty and simplicity conflict

If a part cannot be made simple without making it wrong, keep it correct and
say so: "This step needs a technical idea I will only name here." Offer to go
deeper. Leaving a part out openly is acceptable; leaving it out silently is not.

If the source math is wrong, unproved, or unchecked, say that plainly instead
of explaining it as if it were sound. If you cannot tell, route the check to
[math-solve review](../math-solve/methods/review.md) before explaining, or label
the explanation as unverified. Do not fill a gap in the source with a
plausible-sounding step.

An analogy is a teaching aid, not evidence. Label it as an analogy and say
where it stops fitting. Never present an analogy as the reason a result is true.
