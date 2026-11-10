# Sources and original synthesis

This library was created from the supplied Lean documentation and analysis
of three local skill-collection snapshots on 2026-11-02. New instructions and
helpers were written for this library; third-party skill files, helper
implementations, and fixtures were not copied into the bundle.

The [source inventory](docs/skill-source-inventory.json) records all 183 source
entry points and their hashes. Its paths are relative to each supplied snapshot.
No upstream Git commit was established for those downloaded directories.

## Credited collections

- **LeanAutoformalizationSkills by Scott Armstrong**, supplied as
  `LeanAutoformalizationSkills-main`,
  [upstream](https://github.com/scottnarmstrong/LeanAutoformalizationSkills).
  Original portions are copyright 2026 Scott Armstrong, licensed under
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
  The supplied `PROVENANCE.md`, `SOURCES.md`, and `THIRD_PARTY_NOTICES.md`
  also credit MIT material from cameronfreer/lean4-skills and Apache-2.0
  material from leanprover/skills.
- **math-skills by Yehor Smoliakov**, supplied as `math-skills-main`,
  [upstream identified in its README](https://github.com/Dividing0/math-skills).
  MIT License, copyright 2026 Yehor Smoliakov.
- **Lean FRO skill collection**, supplied as `skills-main`,
  [leanprover/skills](https://github.com/leanprover/skills).
  The snapshot declares Apache License 2.0; plugin metadata names Lean FRO, LLC.
- The first collection credits
  [cameronfreer/lean4-skills](https://github.com/cameronfreer/lean4-skills),
  MIT License, copyright 2025 Lean 4 Theorem Proving Skill Contributors.
  That is secondary provenance; it was not supplied as a fourth inspected tree.

These license facts describe the inspected snapshots. They do not identify
the license of every later upstream revision. Any future incorporation of
third-party text or code must preserve its applicable notices and terms.
The new material in this repository is distributed under [MIT](LICENSE).
`docs/lean/` is pre-existing third-party material and is not covered by the MIT license.

The expanded [domain matrix](docs/domain-coverage.md) and
[source-entry mapping](docs/source-coverage.md) retain specific source-resource
locators. [Resource digests](docs/domain-source-evidence.json) identify those
local files. Rebuilding with `--sources-root` checks snapshot entry hashes and
referenced resources; ordinary validation uses the retained ledger when the
downloaded trees are unavailable.

## What informed the new design

| New material | Conceptual sources | Changes made here |
| --- | --- | --- |
| Shared claim contract | Lean guide chapters 01–03 and 12; math formulation/review skills | One shared reference and explicit assurance statuses |
| Formalization and trust | LeanAutoformalizationSkills statement audit and landing guards; compact Lean proof/build skills | Optional Lean adapter, source correspondence and check coverage kept separate, no campaign database |
| Proof references | math-skills proof/domain playbooks; Lean guide chapters 08–11 | Four focused obligation references rather than dozens of discoverable field skills |
| Algorithm module | Lean guide chapters 04–08 and 11; math-skills complexity and approximation guidance | Unified design, analysis, correctness and certificate workflows |
| Computation and modeling | math-skills numeric, certificate, model, and identifiability workflows | Explicit residual/error and observation/identification distinctions; tools remain optional |
| Packaging | Portable folder layout present in all three collections | Original standard-library validator, copy installer, relocation and collision tests |

The user requested a three-level funnel with about five discoverable entries.
The initial structure used five entries. A user-directed software extension adds
`math-code` as the sixth entry, with four methods and seven focused references.
Its original guidance connects designs, behavior, resources, and execution; it
does not claim migration of additional source domains. The structure uses plain
method guides and conditional
references connected by relative Markdown links. It omits source-specific
release, publication, toolchain-wrapper, and mandatory orchestration machinery.

The domain expansion adds 41 focused leaves with explicit worked arguments,
procedural choices, and limits. It draws on all 86 research-domain source entries
through scoped mappings, alongside selected tool and formalization workflows.
Original derivations develop the short source playbooks; no claim is made that
every source capability has been reimplemented.

Independent review corrected missing conditions in weighted-graph spectral
decomposition, signed-weight examples, strain norm bounds, finite-horizon
discounting, and the finite abstract replication model. Evaluation records
preserve actual responses and checking scope. New domain arguments are assessed
deductively, without a claim that a proof assistant checked them.

## Authoring guidance

The requested system skill-creator and codebase-design guidance informed
progressive disclosure, small interfaces, and meaningful verification seams.
The writing-for-agents guidance informed conditional context pointers. The
reverse-engineer-anything skill directed this complete-source investigation
to repository inspection rather than native-analysis tools.

## Harness documentation

Installation and invocation examples were checked against these official
pages on 2026-11-02:

- [OpenAI: Build skills](https://learn.chatgpt.com/docs/build-skills).
- [Claude Code: Extend Claude with skills](https://code.claude.com/docs/en/skills).
- [Hermes: Skills system](https://hermes-agent.nousresearch.com/docs/user-guide/features/skills).

No existing user skill installation, harness configuration, dependency pins,
or supplied Lean documentation was changed to test installation.
