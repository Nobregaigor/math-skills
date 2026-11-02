# Bundle provenance and license

These skills and their supporting resources are original synthesis.
Their conceptual inputs were the supplied Lean guide and three local snapshots:

- [LeanAutoformalizationSkills by Scott Armstrong](https://github.com/scottnarmstrong/LeanAutoformalizationSkills),
  original portions copyright 2026 Scott Armstrong, CC BY 4.0. Its source
  fidelity, assumption audit, and exact-type checking practices informed
  the formalization guidance here.
- [math-skills by Yehor Smoliakov](https://github.com/Dividing0/math-skills),
  copyright 2026 Yehor Smoliakov, MIT. Its broad workflows informed
  domain applicability, numerical reasoning, modeling, and certificates.
- [leanprover/skills](https://github.com/leanprover/skills), Apache-2.0;
  supplied metadata names Lean FRO, LLC. Its Lean development workflows
  informed diagnosis, local discovery, and targeted checking.

The first collection also credits
[cameronfreer/lean4-skills](https://github.com/cameronfreer/lean4-skills),
MIT, copyright 2025 Lean 4 Theorem Proving Skill Contributors. This is
secondary provenance, rather than a fourth independently inspected snapshot.

Third-party skill bodies and helper code were not copied into this bundle.
The new design consolidates the workflows into a `math` router and six workflow entries,
linked methods, and conditional references, without source-specific release
or orchestration machinery. Source inventories and evaluation records travel
with the repository; these instructions do not depend on those records.
The sixth entry, math-code, adds original user-directed guidance for software
design exploration, verification, debugging, and optimization across languages.

## MIT License for this bundle

Copyright (c) 2026 math-skills contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
