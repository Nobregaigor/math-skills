# Information, codes, and cryptographic guarantees

Use for entropy and channel arguments, finite error-correcting codes, and
mathematical security proofs. State the alphabet, probability law, adversary,
and guarantee before combining them. Reliability and secrecy are distinct claims.

## Information quantities and channel scope

For a finite law, verify nonnegative masses summing to one and fix a logarithm
base. Use `0 log 0=0`. Mutual information depends on the joint law, not only
on covariance; pairwise moment calculations do not establish independence.

For a channel, separate the mutual information of one selected input law from
capacity, which optimizes over the allowed input laws. A coding theorem also
needs the block model, memory assumptions, error criterion, and any input cost.
For data processing, prove the required Markov or conditional-independence relation.

### Worked capacity bound for a binary channel

Let `Y=X xor N`, where `N` is independent Bernoulli(`p`) and `X` is any bit.
Conditional on `X`, the output has binary entropy `h_2(p)`. Therefore
`I(X;Y)=H(Y)-h_2(p)<=1-h_2(p)`, since a binary variable has entropy at most
one bit. A fair `X` makes `Y` fair, achieving equality. Maximizing over inputs
thus gives capacity `1-h_2(p)` for this single-use binary symmetric channel.
Endpoint values follow with the zero-log convention, including `p=0,1`.

For continuous variables, differential entropy requires the needed density and
integrability and changes under rescaling. It may be negative. Avoid subtracting
undefined or infinite entropies; use a well-defined relative-entropy expression
or resolve the integrability obligation first.

## Linear codes: prove the code and the decoder separately

Fix a finite field, block length, and generator or parity-check matrix.
The code `ker H` has dimension `n-rank(H)`. In a linear code, minimum Hamming
distance equals the minimum nonzero codeword weight. For a nonlinear code,
check distances between distinct codewords instead.

If minimum distance is `d`, balls of integer radius `t` are disjoint when
`2t<d`, by the triangle inequality. A particular decoder still needs a proof
that it returns the correct word under that error model.
Known-position erasures have a different criterion: surviving coordinates must
distinguish codewords. Any `d-1` erasures are recoverable, whereas the analogous
number of unknown-position errors need not be.

### Worked construction: a binary length-seven code

Let the columns of `H` be the seven distinct nonzero vectors of `F_2^3`.
Define `C={c in F_2^7 : Hc=0}`.
Three columns are the coordinate basis, so `rank H=3` and `dim C=4`.
No column is zero, so no weight-one word lies in `C`.
No two columns agree, so no weight-two word lies in `C`.
The columns `e_1,e_2,e_1+e_2` sum to zero, giving a weight-three word.
Hence `C` has minimum distance exactly three.

If the received word is `r=c+e_j`, its syndrome is `Hr=H e_j`, the `j`th
column. Uniqueness of nonzero columns identifies `j`; flipping that bit
recovers `c`. Syndrome zero corresponds to the no-error branch under the
at-most-one-error promise. This proves the promised decoder, not arbitrary
multi-error detection or correction. Two errors can mimic a third column.

An exact certificate can include row reduction over the stated finite field,
a low-weight witness, and the syndrome table. A matrix rank over the rationals
does not substitute for its rank over `F_2`.

## Finite perfect secrecy and correctness

Let messages and keys belong to the same finite additive group `G`, with
`K` uniform and independent of `M`. Encrypt by `C=M+K` and decrypt by
`M=C-K`. For every message `m` and ciphertext `c`,

```text
Pr(C=c | M=m) = Pr(K=c-m) = 1/|G|.
```

Thus the ciphertext law is independent of the message for every message prior,
and decryption is correct by the group laws. Both independence and uniformity
enter the argument. For an arbitrary finite deterministic encryption table,
compare conditional ciphertext distributions for secrecy and check injectivity
of each positive-probability key row for decryptability.

Reusing the same group key on two messages reveals
`C_1-C_2=M_1-M_2`. A single-use secrecy proof does not cover this joint
experiment. Even when each marginal ciphertext is uniform, the pair can leak.
A constant ciphertext can hide messages perfectly while being undecryptable;
secrecy alone is not a usable encryption scheme.

## Computational security and reductions

For an asymptotic security claim, define the security parameter, key generation,
message restrictions, permitted oracle queries, challenge game, and advantage
normalization. Information-theoretic secrecy and computational indistinguishability
use different quantifiers and assumptions.

A reduction record needs:

1. The assumed hard problem and distribution of its instances.
2. How a challenger and every oracle response are simulated.
3. The event under which simulation is valid, including forbidden queries.
4. How an adversarial success becomes success for the assumed hard problem.
5. The exact advantage loss, probability of bad events, and resource overhead.

For hybrid games, bound every transition and sum over the actual number of
hybrids, which may depend on the security parameter. Name the assumption used:
hardness of one algebraic problem does not automatically imply hardness of a
different decisional problem. Tiny examples cannot establish asymptotic hardness.

## Verification route and limits

Finite rational probability tables and finite-field decoder equations can be
checked exactly. Keep the model's independence, message space, key use, and
error promise with the certificate. Such checks do not audit an implementation's
randomness source, timing behavior, key storage, or full network protocol.

For a transmission construction, compose guarantees in the order the operations
actually occur, and show what a receiver knows at each step. Correct decoding
and message secrecy require their own arguments even when they share a bit string.

## Source locators read

Original synthesis from `math-skills-main`:

- `research-information-theory/references/domain-playbook.md`
- `research-information-theory/references/method-selection.md`
- `research-information-theory/references/acceptance-cases.md`
- `research-coding-theory/references/domain-playbook.md`
- `research-coding-theory/references/method-selection.md`
- `research-coding-theory/references/acceptance-cases.md`
- `research-mathematical-cryptography/references/playbook.md`
- `research-mathematical-cryptography/references/command-line.md`
