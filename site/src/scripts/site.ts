import { asks, workflows, marks, sessionLines } from '../data';

const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const $ = <T extends Element>(s: string, root: ParentNode = document) => root.querySelector<T>(s);
const $$ = <T extends Element>(s: string, root: ParentNode = document) => [...root.querySelectorAll<T>(s)];

/* ---------- mosaic ---------- */
function turn(p: SVGPathElement, by = 90) {
  const r = Number(p.dataset.r) + by;
  p.dataset.r = String(r);
  p.style.transform = `rotate(${r}deg)`;
}
const turnAll = (svg: Element | null) => svg && $$<SVGPathElement>('path', svg).forEach((p, i) => setTimeout(() => turn(p), reduce ? 0 : i * 35));

// free mosaics: each tile turns under the pointer
$$<SVGSVGElement>('svg.mosaic:not([data-group])').forEach((svg) =>
  $$<SVGGElement>('g', svg).forEach((g) => {
    const p = g.querySelector('path')!;
    g.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') turn(p); });
    g.addEventListener('pointerdown', () => turn(p)); // touch visitors turn tiles by tapping
  }));

// grouped mosaics turn together with their owner
$$<HTMLElement>('.brand, [data-group-owner], [data-shuffle]').forEach((el) => {
  const m = $('svg.mosaic', el);
  el.addEventListener('pointerenter', () => turnAll(m));
  el.addEventListener('click', () => turnAll(m));
});

// shuffle re-deals the playfield's colors and turns, tile by tile
const field = $<SVGSVGElement>('#playfield');
$('[data-shuffle]')?.addEventListener('click', () => {
  if (!field) return;
  const pal = field.dataset.palette!.split(',');
  const pick = () => pal[Math.floor(Math.random() * pal.length)];
  $$<SVGGElement>('g', field).forEach((g, i) => {
    const deal = () => {
      const a = pick();
      let b = pick();
      if (a === b) b = pal[(pal.indexOf(a) + 1) % pal.length];
      g.querySelector('rect')!.style.fill = `var(--${a})`;
      const p = g.querySelector('path')!;
      p.style.fill = `var(--${b})`;
      turn(p, 90 * (1 + Math.floor(Math.random() * 3)));
    };
    reduce ? deal() : setTimeout(deal, ((i % 10) + Math.floor(i / 10)) * 30);
  });
});

/* ---------- install tabs (WAI-ARIA tabs) ---------- */
const install = $('[data-install]');
if (install) {
  const tabs = $$<HTMLButtonElement>('[role=tab]', install);
  const select = (t: HTMLButtonElement, focus = false) => {
    tabs.forEach((x) => {
      const on = x === t;
      x.setAttribute('aria-selected', String(on));
      x.tabIndex = on ? 0 : -1;
      $<HTMLElement>(`#${x.getAttribute('aria-controls')}`)!.hidden = !on;
    });
    if (focus) t.focus();
  };
  tabs.forEach((t, i) => {
    t.addEventListener('click', () => select(t));
    t.addEventListener('keydown', (e) => {
      const k = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
      if (k) { e.preventDefault(); select(tabs[(i + k + tabs.length) % tabs.length], true); }
    });
  });
  $$<HTMLButtonElement>('[data-copy]', install).forEach((b) =>
    b.addEventListener('click', async () => {
      const label = $('span', b)!;
      try { await navigator.clipboard.writeText(b.dataset.copy!); label.textContent = 'Copied'; }
      catch { label.textContent = 'Select and copy'; }
      setTimeout(() => (label.textContent = 'Copy'), 1600);
    }));
}

/* ---------- router graph + session terminal ---------- */
const MARK = Object.fromEntries(marks.map((m) => [m.state, m.name]));
const skillOf = (id: string) => workflows.find((w) => w.id === id)!.skill;
const log = $<HTMLElement>('[data-log]');
const loaderPaths = $$<SVGPathElement>('[data-loader] path');
const pulse = $<SVGCircleElement>('.pulse');
const askButtons = $$<HTMLButtonElement>('[data-ask]');
const announce = $<HTMLElement>('[data-announce]');
let run = 0;
let spin: number | undefined;

function loading(on: boolean) {
  clearInterval(spin);
  if (!on || reduce || !loaderPaths.length) return;
  let k = 0;
  spin = window.setInterval(() => turn(loaderPaths[k++ % loaderPaths.length]), 180);
}

function print(i: number, speak = false, onDone?: () => void) {
  if (!log) return;
  const a = asks[i], id = ++run;
  log.replaceChildren();
  loading(true);
  const lines = sessionLines(a);
  let n = 0;
  const next = () => {
    if (id !== run) return;
    if (n >= lines.length) {
      loading(false);
      // one summary for screen readers, only after a visitor asked for it
      if (speak && announce) announce.textContent = `Routed to ${skillOf(a.to)}. ` + a.out.map(([m, t]) => `${MARK[m]}: ${t}.`).join(' ');
      log.insertAdjacentHTML('beforeend', '<span class="caret"></span>');
      onDone?.();
      return;
    }
    const l = lines[n++];
    const d = document.createElement('div');
    d.className = l.cls;
    if (l.mark) d.innerHTML = `<svg width="16" height="16" aria-hidden="true"><use href="#m-${l.mark}"/></svg>`;
    d.append(l.text || ' ');
    log.append(d);
    setTimeout(next, reduce ? 0 : l.text ? 220 : 90);
  };
  next();
}

function route(i: number, speak = false, onDone?: () => void) {
  const to = asks[i].to;
  askButtons.forEach((b) => b.setAttribute('aria-pressed', String(Number(b.dataset.ask) === i)));
  $$('.wire').forEach((w) => w.classList.toggle('on', w.id === `w-${to}`));
  $$('[data-node]').forEach((n) => n.classList.toggle('on', (n as HTMLElement).dataset.node === to));
  print(i, speak, onDone);
  const wire = $<SVGPathElement>(`#w-${to}`);
  if (reduce || !wire || !pulse) return;
  const L = wire.getTotalLength();
  let t0: number | undefined;
  const step = (t: number) => {
    t0 ??= t;
    const k = Math.min((t - t0) / 700, 1), e = 1 - Math.pow(1 - k, 4), pt = wire.getPointAtLength(e * L);
    pulse.setAttribute('cx', String(pt.x)); pulse.setAttribute('cy', String(pt.y));
    pulse.style.opacity = k < 1 ? '1' : '0';
    if (k < 1) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}

let current = 1, touched = false;
askButtons.forEach((b) => b.addEventListener('click', () => { touched = true; current = Number(b.dataset.ask); route(current, true); }));

// autoplay: when a session finishes printing, wait a beat, then route a different random request.
// Stops for good once the visitor picks one. Holds while the pointer rests on the graph or the session,
// while neither is on screen, or while the tab is hidden. Never under reduced motion.
const HOLD = 3000;
const zones = $$<HTMLElement>('.graph, #session');
let hovering = false;
const onScreen = new Set<Element>();
zones.forEach((z) => {
  z.addEventListener('pointerenter', () => (hovering = true));
  z.addEventListener('pointerleave', () => (hovering = false));
});
const watch = new IntersectionObserver((es) => es.forEach((e) => (e.isIntersecting ? onScreen.add(e.target) : onScreen.delete(e.target))), { threshold: .25 });
zones.forEach((z) => watch.observe(z));
function cycle() {
  if (touched || reduce) return;
  if (hovering || !onScreen.size || document.hidden) { setTimeout(cycle, 1000); return; }
  let next = current;
  while (next === current) next = Math.floor(Math.random() * asks.length);
  current = next;
  route(current, false, () => setTimeout(cycle, HOLD));
}
route(current, false, () => setTimeout(cycle, HOLD));

/* ---------- sort the mosaic: a real insertion sort on tile colors, animated swap by swap ---------- */
const sortStat = $<HTMLElement>('[data-sort-stat]');
const colorOf = (el: SVGElement) => /--([\w-]+)/.exec(el.style.fill)?.[1] ?? '';
let sorting = 0;
$('[data-sort]')?.addEventListener('click', () => {
  if (!field || !sortStat) return;
  const id = ++sorting;
  field.classList.add('sorted');
  const pal = field.dataset.palette!.split(',');
  const tiles = $$<SVGGElement>('g', field).map((g) => ({ rect: g.querySelector('rect')!, path: g.querySelector('path')! }));
  const state = tiles.map((t) => ({ a: colorOf(t.rect), b: colorOf(t.path), r: t.path.dataset.r! }));
  const key = (i: number) => pal.indexOf(state[i].a);
  const swaps: number[] = [];
  let comparisons = 0;
  for (let i = 1; i < state.length; i++) {
    for (let j = i; j > 0; j--) {
      comparisons++;
      if (key(j - 1) <= key(j)) break;
      [state[j - 1], state[j]] = [state[j], state[j - 1]];
      swaps.push(j);
    }
  }
  // replay the swaps on the live tiles
  const live = tiles.map((t) => ({ a: colorOf(t.rect), b: colorOf(t.path) }));
  const paint = (k: number) => {
    tiles[k].rect.style.fill = `var(--${live[k].a})`;
    tiles[k].path.style.fill = `var(--${live[k].b})`;
  };
  const apply = (j: number) => { [live[j - 1], live[j]] = [live[j], live[j - 1]]; paint(j - 1); paint(j); };
  const done = () => (sortStat.textContent = swaps.length
    ? `insertion sort · ${comparisons} comparisons · ${swaps.length} swaps`
    : `already sorted · ${comparisons} comparisons · 0 swaps`);
  if (reduce) { swaps.forEach(apply); done(); return; }
  const perFrame = Math.max(4, Math.ceil(swaps.length / 120));
  let n = 0;
  const step = () => {
    if (id !== sorting) return;
    for (let k = 0; k < perFrame && n < swaps.length; k++) apply(swaps[n++]);
    sortStat.textContent = `insertion sort · ${n} / ${swaps.length} swaps`;
    n < swaps.length ? requestAnimationFrame(step) : done();
  };
  requestAnimationFrame(step);
});
// a shuffle cancels any running sort and clears its result
$('[data-shuffle]')?.addEventListener('click', () => { sorting++; field?.classList.remove('sorted'); if (sortStat) sortStat.textContent = ''; });

/* ---------- symbol trail: math glyphs follow a mouse or trackpad ----------
   Background layer only: a glyph spawns when the pointer is directly over page ground
   (a section, a layout wrapper). Over anything read, clicked or watched — text, buttons,
   tabs, the graph, cards, tiles, the terminal — the event target is that element, so nothing spawns. */
const GROUND = 'body, main, header, footer, section, .wrap, .hero-grid, .finale-grid, .session';
if (!reduce && matchMedia('(pointer: fine)').matches) {
  const SYMBOLS = ['∑', '∫', '∀', '∃', '⊢', 'λ', 'π', '∞', '√', '∂', '≤', '≡', '∈', '⟨⟩', '∎'];
  const ON_VIOLET = ['yellow', 'coral', 'mint', 'pink', 'sky'];
  const ON_PAPER = ['violet-500', 'coral', 'mint', 'violet-700'];
  let lx = -1e3, ly = -1e3, live = 0;
  addEventListener('pointermove', (e) => {
    if (e.pointerType !== 'mouse' || e.buttons || !(e.target as Element).matches?.(GROUND)) return;
    if (Math.hypot(e.clientX - lx, e.clientY - ly) < 44 || live > 18) return;
    lx = e.clientX; ly = e.clientY; live++;
    const dark = (e.target as Element).closest?.('.hero, .finale, .term, .proof');
    const pal = dark ? ON_VIOLET : ON_PAPER;
    const g = document.createElement('span');
    g.className = 'glyph-trail';
    g.setAttribute('aria-hidden', 'true');
    g.textContent = SYMBOLS[Math.floor(Math.random() * SYMBOLS.length)];
    g.style.color = `var(--${pal[Math.floor(Math.random() * pal.length)]})`;
    document.body.append(g);
    const x = e.clientX - 8, y = e.clientY - 12, spin = (Math.random() - .5) * 50;
    g.animate(
      [{ transform: `translate(${x}px, ${y}px) scale(.6)`, opacity: 0 },
       { transform: `translate(${x}px, ${y - 6}px) scale(1)`, opacity: 1, offset: .15 },
       { transform: `translate(${x}px, ${y - 34}px) rotate(${spin}deg) scale(.9)`, opacity: 0 }],
      { duration: 1100, easing: 'cubic-bezier(.16,1,.3,1)' },
    ).onfinish = () => { g.remove(); live--; };
  }, { passive: true });
}

/* ---------- workflow deck: a tag flips over and its back opens as a dialog ---------- */
const deck = $<HTMLDialogElement>('[data-deck]');
if (deck) {
  const card = $<HTMLElement>('.wf-card', deck)!;
  const panels = $$<HTMLElement>('[data-panel]', deck);
  let origin: HTMLElement | null = null;
  const EASE_IN = 'cubic-bezier(.5,0,.75,0)', EASE_OUT = 'cubic-bezier(.16,1,.3,1)';

  const show = (id: string) => panels.forEach((p) => {
    const on = p.dataset.panel === id;
    p.hidden = !on;
    // the dialog is named by whichever panel's title is showing
    $('[data-title]', p)?.toggleAttribute('id', false);
    if (on) $('[data-title]', p)!.id = 'wf-title';
  });

  // transform that maps the dialog card onto a tag's on-screen box
  const toTag = (tag: HTMLElement) => {
    const a = tag.getBoundingClientRect(), b = card.getBoundingClientRect();
    return `translate(${a.left + a.width / 2 - (b.left + b.width / 2)}px, ${a.top + a.height / 2 - (b.top + b.height / 2)}px) scale(${a.width / b.width}, ${a.height / b.height})`;
  };

  async function open(tag: HTMLElement) {
    origin = tag;
    show(tag.dataset.open!);
    if (reduce) { deck.showModal(); card.scrollTop = 0; return; }
    await tag.animate([{ transform: 'rotateY(0)' }, { transform: 'rotateY(90deg)' }], { duration: 170, easing: EASE_IN }).finished;
    tag.style.visibility = 'hidden';
    deck.showModal();
    card.scrollTop = 0;
    await card.animate([{ transform: `${toTag(tag)} rotateY(-90deg)` }, { transform: 'none' }], { duration: 460, easing: EASE_OUT }).finished;
  }

  async function close() {
    const tag = origin;
    if (!reduce && tag) {
      await card.animate([{ transform: 'none' }, { transform: `${toTag(tag)} rotateY(-90deg)` }], { duration: 300, easing: EASE_IN }).finished;
    }
    deck.close();
    if (tag) {
      tag.style.visibility = '';
      if (!reduce) tag.animate([{ transform: 'rotateY(90deg)' }, { transform: 'rotateY(0)' }], { duration: 260, easing: EASE_OUT });
      tag.focus();
    }
  }

  // follow a hand-off: the card flips in place to the other workflow
  async function go(id: string) {
    if (!reduce) await card.animate([{ transform: 'none' }, { transform: 'rotateY(90deg)' }], { duration: 160, easing: EASE_IN }).finished;
    show(id);
    card.scrollTop = 0;
    if (!reduce) await card.animate([{ transform: 'rotateY(-90deg)' }, { transform: 'none' }], { duration: 260, easing: EASE_OUT }).finished;
    $<HTMLButtonElement>('[data-close]', deck)!.focus();
  }

  $$<HTMLElement>('[data-open]').forEach((t) => t.addEventListener('click', () => open(t)));
  $('[data-close]', deck)!.addEventListener('click', close);
  $$<HTMLButtonElement>('[data-go]', deck).forEach((b) => b.addEventListener('click', () => go(b.dataset.go!)));
  deck.addEventListener('cancel', (e) => { e.preventDefault(); close(); });            // Esc
  deck.addEventListener('click', (e) => { if (e.target === deck) close(); });           // backdrop
}
