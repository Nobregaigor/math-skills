---
name: math-skills
description: Math skills for coding agents: proofs, algorithms, and computation, with every claim marked proved, computed, machine-checked, or open.
colors:
  violet-900: "#22105e"
  violet-700: "#3d1fb0"
  violet-500: "#6a4cf0"
  violet-300: "#b3a3ff"
  violet-100: "#ece7ff"
  violet-50: "#f7f5ff"
  ink: "#1a1033"
  ink-2: "#4a4166"
  paper: "#fdfcff"
  rule: "#d9d2f2"
  on-violet: "#e4ddff"
    term-rule: "#3a2a86"
  yellow: "#ffc93c"
  coral: "#ff6b4a"
  mint: "#28c4a0"
  pink: "#ff8fc8"
  sky: "#8fd3ff"
typography:
  display:
    fontFamily: "Bricolage Grotesque Variable, sans-serif"
    fontSize: "clamp(44px, 6vw, 84px)"
    fontWeight: 800
    lineHeight: 0.95
    letterSpacing: "-0.015em"
  headline:
    fontFamily: "Bricolage Grotesque Variable, sans-serif"
    fontSize: "clamp(34px, 4vw, 54px)"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "-0.015em"
  numeral:
    fontFamily: "Bricolage Grotesque Variable, sans-serif"
    fontSize: "clamp(36px, 4vw, 54px)"
    fontWeight: 800
    lineHeight: 0.9
    letterSpacing: "-0.04em"
  title:
    fontFamily: "Bricolage Grotesque Variable, sans-serif"
    fontSize: "21px"
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: "-0.01em"
  body:
    fontFamily: "Schibsted Grotesk, sans-serif"
    fontSize: "17px"
    fontWeight: 400
    lineHeight: 1.55
  lede:
    fontFamily: "Schibsted Grotesk, sans-serif"
    fontSize: "20px"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "Schibsted Grotesk, sans-serif"
    fontSize: "15px"
    fontWeight: 600
    lineHeight: 1
  mono:
    fontFamily: "JetBrains Mono Variable, monospace"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.7
  math:
    fontFamily: "Math Glyphs, STIX Two Math, Cambria Math, serif"
    fontWeight: 400
rounded:
  tile-sm: "3px"
  badge: "5px"
  control: "8px"
  tab: "9px"
  tag: "10px"
  card: "14px"
  stat: "18px"
  playfield: "22px"
  pill: "999px"
spacing:
  gutter: "28px"
  wrap: "1180px"
  section: "96px"
  block: "48px"
  grid-gap: "18px"
  graph-paper: "28px"
components:
  button-primary:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "13px 20px"
  button-ghost:
    backgroundColor: "transparent"
    textColor: "currentColor"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "13px 20px"
  button-copy:
    backgroundColor: "{colors.violet-50}"
    textColor: "{colors.violet-700}"
    rounded: "{rounded.control}"
    padding: "9px 12px"
  button-copy-hover:
    backgroundColor: "{colors.violet-100}"
  install-card:
    backgroundColor: "#ffffff"
    textColor: "{colors.ink}"
    rounded: "{rounded.card}"
    width: "560px"
  install-tab-selected:
    backgroundColor: "{colors.violet-100}"
    textColor: "{colors.violet-700}"
    rounded: "{rounded.tab}"
    padding: "10px 14px"
  ask-pill-on-violet-selected:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    padding: "9px 14px"
  ask-pill-on-paper-selected:
    backgroundColor: "{colors.violet-700}"
    textColor: "#ffffff"
    rounded: "{rounded.pill}"
    padding: "9px 14px"
  certificate-tag:
    backgroundColor: "#ffffff"
    textColor: "{colors.ink}"
    rounded: "10px 10px 10px 34px"
    padding: "34px 20px 20px"
  certificate-tag-router:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
  stat-caption:
    backgroundColor: "#ffffff"
    textColor: "{colors.ink}"
    rounded: "12px"
    padding: "12px 14px"
  session-terminal:
    backgroundColor: "{colors.violet-900}"
    rounded: "{rounded.card}"
  router-hub:
    backgroundColor: "{colors.yellow}"
    textColor: "{colors.ink}"
    rounded: "14px"
---

# Design System: math-skills

## Overview

**Creative North Star: "The Certified Mosaic"**

A committed violet field carries the opening and the close; a cool violet-tinted paper with a faint graph-paper ground carries the reading in between. Everything ornamental is one Truchet tile, a square split by two quarter-circles in two palette colors, which turns a quarter at a time. Information sits on ink-outlined white certificate tags with a punch hole. The page's own subject, evidence, is drawn in its signature device: four evidence marks whose ring stroke (solid, double, dashed, broken) carries the state.

The mood is bright, exact and playful. Big, heavy, tightly set display type with optical sizing does the shouting. Body copy is plain and calm. Mono shows up only where something can be typed or was computed. A math layer of real symbols set in Noto Sans Math (∑ ∫ ∀ ∃ ⊢ λ ∎) lives in the lowest layer: a graph-paper ground, a pointer trail that appears only over bare page ground, and ∎ marks closing an argument. It is the world's native material, kept apart from the mosaic and from anything a visitor reads or uses. The system rejects two looks by name: the dark terminal with neon accents of developer-tool pages, and the cream academic paper.

Density is generous. Sections breathe at 96px, and grids are four across, collapsing to two and then one. Motion is tile-level: quarter turns on a long ease-out, staggered tile by tile, and all of it is removed under reduced motion.

**Key Characteristics:**
- A violet-700 field for the hero and finale, and paper with graph-paper ground between them.
- The Truchet mosaic as the single ornament system, pure tiles with no symbols in it.
- Math symbols on the ground layer only: graph paper, a background pointer trail and ∎ marks.
- Evidence marks that tell their states apart by stroke, never by hue alone.
- Ink-outlined white certificate tags with a punch hole and one long corner.
- Yellow for action, route, focus and selection.
- Bricolage Grotesque (opsz) at 800 for display, Schibsted Grotesk for body, and JetBrains Mono only for real commands, code and data.

## Colors

A saturated violet ramp holds the structure, and a sweet five-hue Truchet palette (coral, yellow, mint, pink, sky, plus violet-500) supplies the color; ink and violet-tinted paper do the reading.

### Primary
- **Field Violet** (violet-700): The committed ground of the hero and finale. Also used for the selected ask pill on paper, the router-graph punch holes, and the badge tiles of the router tag.
- **Night Violet** (violet-900): The session terminal and the Lean proof panel. These are dark panels set inside paper sections, never the page ground.
- **Signal Violet** (violet-500): Accent on paper: the shell prompt `$`, ∎ marks on paper, focus rings on paper and inside the install card, and one mosaic color.
- **Lilac Wash** (violet-300 / violet-100 / violet-50): Resting router wires and terminal chrome text (300), selected tab fill (100), and hover and copy-button fill (50).

### Secondary
- **Action Yellow** (yellow): The action-and-route color, used for primary buttons, the `/math` hub, the lit wire and selected node, the selected ask pill on violet, route lines and the caret in the terminal, the router certificate tag, the focus ring on violet, and `::selection`.

### Tertiary
- **Truchet Palette** (coral, mint, pink, sky, with yellow and violet-500): Mosaic tiles and workflow port colors. Each workflow keeps one port color everywhere it appears: Solve sky, Prove coral, Algorithms mint, Compute violet-500, Formalize yellow, Code pink, Explain paper. Mint also marks established results in the terminal and Lean panel. Pink and sky color Lean keywords and types.

### Neutral
- **Ink** (ink): Body text on paper, every outline (tags, stat tiles, graph nodes, playfield).
- **Muted Ink** (ink-2): Secondary copy, sub-heads and footer text (9.2:1 on paper).
- **Cool Paper** (paper): The reading ground. It is violet-tinted, never cream.
- **Hairline** (rule): Dividers between evidence states, the install command border and resting ask-pill borders.
- **On-Violet Text** (on-violet): Lede and nav links on the violet field.
- **Terminal Rule** (term-rule): Dividers inside the night-violet panels.
- **Graph Paper** (`rgba(106, 76, 240, .07)`, the `--grid` custom property): 1px lines on a 28px square behind the paper sections.

### Named Rules
**The Yellow Is a Verb Rule.** Outside mosaic tiles and the Formalize port, yellow appears only on things you can do or follow: action, route, focus, selection. If a yellow element cannot be pressed and does not mark a path, it should not be yellow.

**The Two Fields Rule.** The page has two grounds, violet-700 and paper. Night violet appears only as framed panels (terminal, proof) inside paper, never as a section ground.

## Typography

**Display Font:** Bricolage Grotesque Variable with its optical-size axis on (`font-optical-sizing: auto`), sans-serif fallback
**Body Font:** Schibsted Grotesk (400, 500, 600), sans-serif fallback
**Mono Font:** JetBrains Mono Variable, monospace fallback
**Math Font:** Noto Sans Math, self-hosted from `site/src/fonts` as "Math Glyphs", with STIX Two Math and Cambria Math as fallbacks

**Character:** A heavy, slightly quirky grotesque at display sizes over a level-headed body grotesque. The pairing reads confident but never shouty in the running text.

### Hierarchy
- **Display** (800, clamp(44px, 6vw, 84px), 0.95, -0.015em, balanced wrap): The hero H1 only.
- **Headline** (800, clamp(34px, 4vw, 54px), 1, -0.015em, max 18ch): Section H2s. Short, declarative, ending with a period.
- **Numeral** (800, clamp(36px, 4vw, 54px), 0.9, -0.04em): Stat-tile counts only.
- **Title** (700, 21–22px, 1.1, -0.01em): Tag names, evidence-state names, and graph node labels (700 15px); the hub label is 800 20px.
- **Body** (400, 17px, 1.55): Running copy. The sub line under an H2 is 18px in muted ink with a 60ch maximum.
- **Lede** (400, 20px, 1.5, 34ch maximum): Hero lede on violet.
- **Label** (600, 13–15px, 1): Buttons, tabs, mark labels. Sentence case, never uppercase.
- **Mono** (400, 13–14px, 1.7–1.85): Install commands, skill names, `--trust=0`, the Lean source, terminal output and the sort counter.

### Named Rules
**The Typed-or-Computed Rule.** Mono is only for text a person could type or a machine produced: commands, code, skill identifiers, terminal output, counts from a running algorithm. Headings, labels and chrome stay in the grotesques.

**The Symbols-Only Rule.** The math font sets symbols and nothing else, and only in two places: the pointer trail and the ∎ mark. It is never used for words.

## Layout

The content column is 1180px wide with 28px gutters. Sections are padded 96px top and bottom. When two paper sections run together, the second drops its top padding so a mosaic band or the heading carries the break. The hero and finale are two equal columns with gaps of 40px and 48px. The session section is a 0.8fr / 1.2fr split. The Lean panel is a 1.2fr / 0.8fr split.

Collections are four-column grids with 18px gaps: evidence states, certificate tags and stat tiles. Evidence states sit under a 2px ink top rule and are divided by hairlines rather than boxed. Block content starts 48px below its sub line.

Mosaic bands mark the edges between sections: a 180px floor strip under the hero (120px under 960px) and 44px single-row bands between paper sections.

Responsive behavior:
- **At 960px and below,** the hero, finale, session and Lean panels go to a single column. The four-column grids go to two. The nav keeps only the GitHub link.
- **At 600px and below,** the router graph is replaced by a wrapped list of the same tags with the same states. Stat tiles stack in one column with a 210px minimum height in place of the square ratio. The install command stacks under its copy button and scrolls sideways (`white-space: pre`) rather than breaking a command mid-token.
- **At 520px and below,** evidence states and tags go to one column, with hairlines on top in place of side rules. Terminal text drops to 12.5px.

## Elevation & Depth

Depth comes mostly from outline and field contrast: ink strokes at 1.5px on white tags against paper, and night-violet panels inside paper. The few shadows are soft, ambient and dark-tinted, and they mark things that float over a field. There are no hard offset shadows.

### Shadow Vocabulary
- **Card lift** (`box-shadow: 0 14px 30px rgba(0,0,0,.25)`): The white install card on the violet field.
- **Panel lift** (`box-shadow: 0 18px 40px rgba(34,16,94,.28)`): The session terminal on paper.
- **Dialog lift** (`box-shadow: 0 24px 60px rgba(0,0,0,.3)`): The tag back over the dimmed page.
- **Control lift** (`box-shadow: 0 6px 16px rgba(0,0,0,.25)`): Buttons floating on the playfield mosaic.

### Named Rules
**The Outline Before Shadow Rule.** A surface on paper is separated by a 1.5px ink outline first. A shadow is added only when a surface floats over a busy field (violet or mosaic).

## Shapes

The form language comes from the Truchet tile: squares cut by quarter-circles. Corners are moderately rounded and grow with the object: 3px on single copy and loader tiles, 5px on tag badges, 8–10px on controls and tags, 14px on cards and panels, 18px on stat tiles, and 22px on the playfield. Pills (999px) are reserved for buttons and ask chips.

The certificate tag is the signature silhouette: 10px corners with one long 34px bottom-left corner, a 12px punch hole ringed in ink at the top left, and a 26px mosaic badge at the top right. Router graph nodes repeat this shape at small scale, with a punch hole and a colored port square. Outlines are 1.5px ink everywhere. Rings are 50%.

## Components

### Buttons
Warm, round and decisive.
- **Shape:** Full pill (999px), 2px transparent border, 13px × 20px padding, label type at 600 15px, and an optional 16px icon or mosaic tile with an 8px gap.
- **Primary:** Yellow with ink text. On hover the yellow lightens and the button lifts 1px.
- **Ghost:** Transparent with a currentColor border, for use on violet. On hover it gets a 10% white wash.
- **Copy:** Violet-50 fill with violet-700 text, an 8px radius and 9px × 12px padding at 13px, led by a one-tile mosaic. The label swaps to "Copied" for 1.6s.
- **Focus:** A 3px yellow outline at 3px offset on violet. It is violet-500 on paper and in the install card. Playfield buttons get a 3px ink outline plus a 6px white halo.

### Install Card
White on violet with a 14px radius and card lift, 560px maximum width. Agent tabs follow the WAI-ARIA tabs pattern: transparent at rest, violet-50 on hover, violet-100 with violet-700 text when selected, with a 9px radius. The command panel sits under a hairline rule, in mono at 14px, with a non-selectable violet-500 `$ ` prompt.

### Ask Pills
Pill chips for the example requests: 500 14px, 9px × 14px padding, with `aria-pressed` state.
- **On violet:** A white 50% border. When selected, they fill yellow with ink text.
- **On paper:** A hairline border. When selected, they fill violet-700 with white text.

### Certificate Tags
White, a 1.5px ink outline and the long-corner silhouette, with a 200px minimum height. Each has a title, muted copy and the skill name in violet-700 mono at the foot. The router tag is the one yellow tag. On hover a tag tilts -1.2deg and lifts 3px. Its badge tiles turn together on hover or press.

Every tag is a button. Pressing one flips it over: the tag turns 90deg on the Y axis, hides, and its back opens as a native `<dialog>`. The dialog grows out of the tag's own on-screen box and finishes the turn, which takes 460ms with an exponential ease-out. Closing plays the same move in reverse and hands focus back to the tag. Under reduced motion the dialog opens and closes with no flip.

### Docs Pages (Learn, Skills)
`/learn/` renders `docs/lean/*.md` and `/skills/` renders `skills/**/*.md`, straight from the repository through Astro content collections. Nothing is copied: edit the markdown and rebuild.

Each page uses the same parts:
- **Header:** the shared nav on a short violet band, a one-row mosaic seam, then graph paper.
- **Sidebar:** links are plain text, faded to 42% until the pointer or focus enters. The current page stays full strength with the tag treatment: white, ink outline, 8px radius. A 1.5px ink rule on its right splits it from the reading sheet. On phones it folds into a "Library" or "Chapters" disclosure.
- **Reading sheet:** the prose sits on a paper sheet (1px rule border, 18px radius) laid over the graph paper, about 40rem wide at 16px with 1.65 line height, so long text reads on a clean ground. Each h2 after the first opens with a hairline rule.
- **On this page:** a quiet rail of short ticks, one per h2; the tick for the section being read is longer and violet. Hovering or focusing a tick shows only that section's title in a small ink chip to its left, and clicking jumps there. No panel opens over the text. Hidden on phones.

Inside the prose:
- **Code** sits in violet-900 panels with a small language label and a Copy button that appears on hover, with the `certificate-night` Shiki theme, built from site tokens: pink keywords, sky types, yellow function names, mint strings, violet-grey comments.
- **Inline code** sits on a violet-50 chip.
- **Math** renders with KaTeX.
- **Tables and blockquotes** carry the 1.5px ink outline.
- **A skill page** opens with its frontmatter description in a yellow tag box.
- **Learn chapters** end with previous and next tags.
- **Every page** names its source file and links to it on GitHub.

**Links:** relative links between markdown files are rewritten at build time to the page that renders the target. Links to any other repository file go to GitHub.

### Tag Back (workflow dialog)
The back keeps the tag's shape at dialog scale: white, a 1.5px ink outline, a 56px long corner and a violet punch hole. The parts, top to bottom:
- **Header:** a 4×4 mosaic badge in the workflow's port color, the name in display type, and the skill name in mono.
- **Body:** the blurb, then method chips (violet-50 with an ink outline).
- **What comes back:** a yellow box shaped like a tag and closed with ∎.
- **A rule from the skill:** marked with the proved ring.
- **Try asking:** a violet-900 strip with a yellow `>` prompt.
- **Hands off to:** chips with port squares. A chip flips the same dialog over to that workflow.
- **Footer:** a link to the workflow's SKILL.md.

All the copy comes from `skills/<name>/SKILL.md`. Esc, the close button and a click on the backdrop all close it. The backdrop is violet-900 at 60%.

### Evidence Marks (signature)
Ring glyphs drawn as SVG symbols in currentColor, at 22px by default, 56px in the legend and 16px in terminal lines.
- **Proved:** A solid 2px ring with a check.
- **Machine-checked:** A double ring (two 1.4px strokes) with a check.
- **Computed:** A dashed ring (dasharray 3.2 / 2.6) with a wave.
- **Open:** A broken ring with a gap and a center dot.
The stroke pattern and the inner glyph carry the state, so the mark reads in monochrome, in print and under any color-vision difference. Color (mint for established, the warning coral for open in the terminal) only repeats what the shape already says.

### Truchet Mosaic (signature)
One deterministic, build-rendered SVG system with tiles drawn from a palette and seeded. It appears as:
- the 2×2 logo
- the tag badges
- the floor strip and section bands
- the 3×3 stat tiles
- the three-tile terminal loader
- the copy-button tile
- the playfield (10×8)

Every tile is a colored square and two quarter-circles, nothing more; no tile carries a symbol, letter or icon. Tiles turn a quarter on a 0.55s `cubic-bezier(.16, 1, .3, 1)` ease. Free mosaics turn the tile under a mouse pointer or a tap. Grouped mosaics turn all at once, staggered 35ms per tile, when their owner is hovered or pressed. The playfield has **Shuffle**, which redeals colors and turns on a diagonal stagger, and **Sort by color**, a real insertion sort on base colors. The sort replays swap by swap, fades the quarter-circles to 18% opacity so the color bands read, and reports its comparisons and swaps in a mono counter card.

### Router Graph
The `/math` hub is a yellow 14px-radius block with ink text. Seven node tags sit on an ellipse, joined by dashed violet-300 wires (2 / 5 dash) at rest. When a route is selected, its wire turns solid yellow at 3px, its node fills yellow, and a white pulse travels the wire in 700ms. Under 600px this becomes a tag list with the same port colors and the same yellow states.

### Session Terminal
A night-violet panel with a 14px radius and panel lift, with a chrome bar under a term-rule border. The mono body runs 14px at 1.85 line height. Comments are muted lilac, the user line is white, and route lines and the caret are yellow. Evidence lines are led by their mark. A visible footer line labels every simulated run: "Illustrative session, not a recorded run." The final summary is announced once through a polite live region.

### Stat Tiles
Square buttons (one column with a 210px minimum height under 600px) with a 1.5px ink outline and an 18px radius, filled by a two-color 3×3 mosaic. A white caption card sits inside, with a 12px radius and an ink outline, holding the numeral and its label. Pressing a tile turns its tiles. Every numeral is a count from the repository's README or evals.

### Navigation
The brand is a mosaic logo plus "math-skills" in display 800 at 20px. The links are body 500 at 15px in on-violet, turning white and underlined on hover. Under 960px only the GitHub link remains.

### Math Layer
- **∎ mark:** Set in the math font at 0.9em, it closes a section's argument at the end of its sub line. It is violet-500 on paper and aria-hidden.
- **Graph paper:** A 28px grid of 1px lines at 7% violet behind `main` and the footer.
- **Pointer trail:** A background-layer effect. A symbol spawns only when the pointer is directly over page ground (the body, main, header, footer, a section or a layout wrapper). Over anything read, pressed or watched (text, buttons, tabs, the graph, cards, tiles, the terminal) nothing spawns, and nothing spawns while a button is held. Symbols spawn every 44px of mouse travel, with at most 18 alive at once, and rise and fade over 1.1s. On violet they take yellow, coral, mint, pink and sky; on paper, violet-500, violet-700, coral and mint. The trail is mouse and fine-pointer only and absent under reduced motion.

**The Pure Tile Rule.** The mosaic carries no symbols. No math glyph is ever drawn inside a Truchet tile or spawned from one.

**The Ground Layer Rule.** Math symbols belong to the lowest layer. They may appear on page ground, never on a point of attention: no text, control, card, tile, graph or panel ever spawns or hosts a trail glyph.

## Do's and Don'ts

### Do:
- **Do** draw any new evidence state as a ring whose stroke pattern differs from the existing four. Never distinguish states by color alone.
- **Do** make every new ornament a Truchet mosaic with a palette from the tokens and a fixed seed, so it renders without JS.
- **Do** keep yellow for action, route, focus and selection.
- **Do** set real commands, code and data in JetBrains Mono, and everything else in the two grotesques.
- **Do** use Noto Sans Math only for the pointer trail and ∎ marks. Keep them aria-hidden and on the ground layer.
- **Do** outline surfaces on paper with 1.5px ink before reaching for a shadow.
- **Do** label any simulated agent output visibly as illustrative, and take every count from README or evals.
- **Do** remove all transitions and animations under `prefers-reduced-motion` and keep the end state readable.

### Don't:
- **Don't** turn the page into a dark terminal with neon accents. Dark violet belongs only in framed panels inside paper.
- **Don't** warm the paper toward cream or parchment. It stays violet-tinted.
- **Don't** introduce a second decorative system beside the mosaic: no gradient color washes or fills, blobs, illustrations or photo backdrops. The graph-paper ground (1px line gradients) is the math layer's ground, not ornament.
- **Don't** use dashed strokes to mean anything but "computed" inside an evidence mark. Dashed router wires are a resting-path device, not a state.
- **Don't** use math glyphs or Unicode characters as UI icons. Icons are inline SVG symbols.
- **Don't** put symbols inside mosaic tiles, or let the symbol trail spawn over text, controls, cards, tiles, the graph or the terminal.
- **Don't** add hard offset shadows, uppercase eyebrow labels above headings, or a system display face.
- **Don't** set labels, headings or chrome in mono.
