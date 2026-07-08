# Contributing to AI Ops Runbook

## Dev setup

**Prerequisites:** [Bun](https://bun.sh) ≥ 1.1, Node.js ≥ 20 (for type definitions)

```bash
git clone https://github.com/RedBeret/ai-ops-runbook.git
cd ai-ops-runbook
bun install
bun dev          # starts Vite at http://localhost:5173
```

Add your Anthropic API key in the Settings panel — it stays in `localStorage`
and never leaves your browser.

## Commands

```bash
bun dev          # dev server with HMR
bun run build    # type-check + production build → dist/
bun run lint     # ESLint
bun run preview  # serve the dist/ build locally
```

## Project layout

```
src/
├── lib/           # pure logic — detect format, build prompts, call API, export
├── hooks/         # orchestration (useGenerate)
├── components/    # React UI components
├── pages/         # page-level components
├── state/         # Zustand store
└── types/         # shared TypeScript types
```

Keep `src/lib/` free of React imports — those files should be testable without
a DOM. UI state lives in `src/state/`. Side effects live in hooks.

## Adding a new alert format

1. Add the format name to `src/types/index.ts` (`AlertFormat` union)
2. Add a detection heuristic to `src/lib/detect-format.ts` (most-specific pattern first)
3. Add a system prompt branch in `src/lib/prompts.ts`
4. Update the format badge label in `src/components/InputPanel.tsx` if needed

## Pull request guidelines

- Branch from `main`, use `feat/`, `fix/`, or `chore/` prefix
- Keep changes focused — one concern per PR
- `bun run build` must pass before opening a PR
- No AI attribution in commits
