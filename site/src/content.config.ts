import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';

// The site renders the repository's own markdown in place. Nothing is copied: edit docs/lean or skills/ and rebuild.
const keepPath = ({ entry }: { entry: string }) => entry.replace(/\.md$/, '');

export const collections = {
  learn: defineCollection({ loader: glob({ pattern: '*.md', base: '../docs/lean', generateId: keepPath }) }),
  skills: defineCollection({ loader: glob({ pattern: '**/*.md', base: '../skills', generateId: keepPath }) }),
};
