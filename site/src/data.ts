// Every fact on the page comes from README.md and evals/README.md. Do not round up.
export const REPO = 'https://github.com/Nobregaigor/math-skills';

export const installs = [
  { agent: 'Claude Code', cmd: 'claude plugin marketplace add Nobregaigor/math-skills\nclaude plugin install math-skills@nobregaigor' },
  { agent: 'Codex', cmd: 'codex plugin marketplace add Nobregaigor/math-skills\ncodex plugin add math-skills@nobregaigor' },
  { agent: 'Copilot CLI', cmd: 'copilot plugin marketplace add Nobregaigor/math-skills\ncopilot plugin install math-skills@nobregaigor' },
  { agent: 'Cursor & others', cmd: "npx skills@latest add Nobregaigor/math-skills --skill '*' -a cursor" },
];

export type Port = 'sky' | 'coral' | 'mint' | 'violet-500' | 'yellow' | 'pink' | 'paper';
export const workflows: { id: string; name: string; skill: string; port: Port; blurb: string }[] = [
  { id: 'solve', name: 'Solve', skill: 'math-solve', port: 'sky', blurb: 'Pin down a vague problem, find counterexamples, review an argument.' },
  { id: 'prove', name: 'Prove', skill: 'math-prove', port: 'coral', blurb: 'Write a rigorous proof, existence argument, or sharp bound.' },
  { id: 'algorithms', name: 'Algorithms', skill: 'math-algorithms', port: 'mint', blurb: 'Design an algorithm and prove it correct and fast.' },
  { id: 'compute', name: 'Compute', skill: 'math-compute', port: 'violet-500', blurb: 'Calculate symbolically or numerically, run experiments, fit models.' },
  { id: 'formalize', name: 'Formalize', skill: 'math-formalize', port: 'yellow', blurb: 'Check a statement or proof in a proof assistant such as Lean.' },
  { id: 'code', name: 'Code', skill: 'math-code', port: 'pink', blurb: 'Compare designs, verify behavior, debug, optimize.' },
  { id: 'explain', name: 'Explain', skill: 'math-explain', port: 'paper', blurb: 'Explain a result in plain language without overstating it.' },
];

export type MarkState = 'proved' | 'checked' | 'computed' | 'open';
export const marks: { state: MarkState; name: string; text: string }[] = [
  { state: 'proved', name: 'Proved', text: 'A rigorous argument, checked step by step against its stated assumptions.' },
  { state: 'checked', name: 'Machine-checked', text: 'Compiled as a Lean 4 theorem. The double ring means the kernel agreed.' },
  { state: 'computed', name: 'Computed', text: 'Calculated symbolically or numerically, with the method and error said out loud.' },
  { state: 'open', name: 'Open', text: 'Not established. Marked plainly, with what would close it.' },
];

// Illustrative sessions: the page labels them as not recorded runs.
export const asks: { to: string; label: string; q: string; hand?: string; out: [MarkState, string][] }[] = [
  { to: 'prove', label: 'Prove an inequality', q: 'Prove this inequality and tell me when equality holds.',
    out: [['proved', 'the inequality, for all x > 0'], ['proved', 'equality exactly when x = 1']] },
  { to: 'algorithms', label: 'Check an algorithm', q: 'Is this algorithm correct? Give me its running time.', hand: 'math-formalize',
    out: [['checked', 'loop invariant, compiled in Lean'], ['proved', 'runtime O(n log n)'], ['open', 'worst case needs an adversarial input']] },
  { to: 'compute', label: 'Bound an integral', q: 'Check this integral numerically and bound the error.',
    out: [['computed', 'value 0.7468, quadrature'], ['proved', 'error below 1e-6']] },
  { to: 'code', label: 'Debug a failure', q: 'Why does this function fail on large inputs? Prove the fix works.', hand: 'math-prove',
    out: [['computed', 'overflow found at n = 46341'], ['proved', 'fix keeps every result in range']] },
];

export const numbers: { n: string; label: string; code?: string; tail?: string; pal: string[]; seed: number }[] = [
  { n: '8', label: 'skills, one router', pal: ['yellow', 'coral'], seed: 3 },
  { n: '63', label: 'reference notes, loaded on demand', pal: ['mint', 'sky'], seed: 9 },
  { n: '41', label: 'covered domains, each with its limits', pal: ['pink', 'violet-500'], seed: 17 },
  { n: '19', label: 'cases with Lean proofs at', code: '--trust=0', tail: '; one in full, the rest in part', pal: ['sky', 'yellow'], seed: 23 },
];

export const MOSAIC = ['coral', 'yellow', 'mint', 'pink', 'sky', 'violet-500'];

// Card backs: drawn from each workflow's own SKILL.md (skills/<name>/SKILL.md). "ask" is an example request, not a recorded run.
export type Detail = { methods: string[]; returns: string; ask: string; rule?: string; hands: string[] };
export const details: Record<string, Detail> = {
  math: {
    methods: ['Pick one entry', 'Tool check before Lean or Python', 'Depends on list'],
    returns: 'The right workflow for the request. A Standard or Hard answer ends with a Depends on list, each step marked proved, checked, observed, or open.',
    ask: 'Why does this function fail on large inputs? Prove the fix works.',
    rule: 'If no formal proof or executed check ran, the answer says so in one line.',
    hands: ['solve', 'prove', 'algorithms', 'compute', 'formalize', 'code', 'explain'],
  },
  solve: {
    methods: ['Formulation', 'Counterexample search', 'Literature search', 'Review', 'Decomposition'],
    returns: 'A precise claim, an explicit interpretation of anything ambiguous, and the branch that addresses the current obstacle.',
    ask: 'Is this claim even true as stated? Find what breaks it.',
    rule: 'It asks only about ambiguity that changes the answer.',
    hands: ['prove', 'algorithms', 'compute', 'formalize', 'code', 'explain'],
  },
  prove: {
    methods: ['Proof construction', 'Bounds and optimization', 'Algebra and arithmetic', 'Discrete structures', 'Analysis and geometry', 'Probability and optimization', 'Foundations'],
    returns: 'The claim, its assumptions, the complete argument, and any unresolved dependency.',
    ask: 'Prove this inequality and tell me when equality holds.',
    rule: 'A formalization gap and a mathematical gap are reported separately.',
    hands: ['solve', 'algorithms', 'formalize', 'code'],
  },
  algorithms: {
    methods: ['Design', 'Analyze', 'Verify'],
    returns: 'The algorithm or pseudocode, its valid inputs, a correctness argument, termination or failure behavior, and justified resource bounds.',
    ask: 'Is this algorithm correct? Give me its running time.',
    rule: 'Unproved performance claims and bounded tests are labeled apart from general theorems.',
    hands: ['prove', 'compute', 'formalize', 'code'],
  },
  compute: {
    methods: ['Experiments', 'Modeling'],
    returns: 'The result, what it means mathematically, the details needed to reproduce it, and its uncertainty.',
    ask: 'Check this integral numerically and bound the error.',
    rule: "A solver's success flag is only one piece of evidence.",
    hands: ['prove', 'algorithms', 'formalize', 'code'],
  },
  formalize: {
    methods: ['Lean', 'Existing prover', 'Dependency audit'],
    returns: 'The exact checked statements and assumptions, plus every claim that stayed informal and the named reason why.',
    ask: 'Formalize this lemma in my Lean project.',
    rule: 'A claim is called checked only when a checked theorem states it.',
    hands: ['code'],
  },
  code: {
    methods: ['Explore', 'Verify', 'Debug', 'Optimize'],
    returns: 'A design choice, diagnosis, repair, or optimization, with each load-bearing claim stated over a model of the code and checked in Lean when it is installed.',
    ask: 'Compare these two designs for this feature before I build it.',
    rule: 'The theorem must fail on the buggy model and hold on the repaired one.',
    hands: ['solve', 'prove', 'algorithms', 'compute', 'formalize'],
  },
  explain: {
    methods: ['Find the source', 'Pull out the claim', 'Set the level', 'Pitch it', 'Check it back'],
    returns: 'The big idea, context, how it works, and what it does not say, at the same certainty as the source.',
    ask: 'Explain this result to someone without a math background.',
    rule: 'Easier words, never a weaker claim.',
    hands: [],
  },
};

// One session's terminal lines, shared by the live printer and the invisible sizers that fix the terminal's height.
export type Line = { cls: string; text: string; mark?: MarkState };
export function sessionLines(a: (typeof asks)[number]): Line[] {
  const markName = Object.fromEntries(marks.map((m) => [m.state, m.name]));
  const skill = workflows.find((w) => w.id === a.to)!.skill;
  const out: Line[] = [{ cls: 'h', text: '# you' }, { cls: 'u', text: '> ' + a.q }, { cls: '', text: '' }, { cls: 'h', text: '# router' }, { cls: 'r', text: 'route → ' + skill }];
  if (a.hand) out.push({ cls: '', text: '' }, { cls: 'h', text: '# handoff' }, { cls: 'r', text: `→ ${a.hand}, same claim` });
  out.push({ cls: '', text: '' }, { cls: 'h', text: '# evidence' });
  a.out.forEach(([m, t]) => out.push({ cls: 'line ' + (m === 'open' ? 'warn' : 'ok'), text: `${markName[m].padEnd(16)}${t}`, mark: m }));
  return out;
}
