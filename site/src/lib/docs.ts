import type { CollectionEntry } from 'astro:content';

/** The first "# " heading of a markdown body, with inline code ticks removed. */
export const titleOf = (body = '', fallback = '') => (/^#\s+(.+)$/m.exec(body)?.[1] ?? fallback).replace(/`/g, '');

/** The first prose paragraph after the title, for the page description. */
export function summaryOf(body = '') {
  const para = body.replace(/^---[\s\S]*?---/, '').split(/\n\s*\n/).map((p) => p.trim())
    .find((p) => p && !p.startsWith('#') && !p.startsWith('```') && !p.startsWith('|') && !p.startsWith('-'));
  const text = (para ?? '').replace(/\s+/g, ' ').replace(/\[([^\]]+)\]\([^)]*\)/g, '$1').replace(/[`*_]/g, '');
  return text.length > 158 ? text.slice(0, 155).replace(/\s+\S*$/, '') + '…' : text;
}

export const isSkillEntry = (e: CollectionEntry<'skills'>) => e.id.endsWith('/SKILL');
export const skillOf = (e: CollectionEntry<'skills'>) => e.id.split('/')[0];

// Router first, then the workflows, matching the home page.
export const SKILL_ORDER = ['math', 'math-solve', 'math-prove', 'math-algorithms', 'math-compute', 'math-formalize', 'math-code', 'math-explain'];
