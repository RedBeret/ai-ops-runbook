# AI Ops Runbook Generator

Paste an alert or incident — get a structured operational runbook back in seconds.

Supports PagerDuty, Prometheus/Alertmanager, Kubernetes events, and plain-text descriptions. Runs entirely in the browser. Your API key stays local.

[![CI](https://github.com/redberet/ai-ops-runbook/actions/workflows/ci.yml/badge.svg)](https://github.com/redberet/ai-ops-runbook/actions/workflows/ci.yml)
[![Deploy](https://github.com/redberet/ai-ops-runbook/actions/workflows/deploy.yml/badge.svg)](https://github.com/redberet/ai-ops-runbook/actions/workflows/deploy.yml)

## Architecture

```mermaid
graph LR
    subgraph browser["Browser (no backend)"]
        IP[InputPanel\nalert text]
        FD[detect-format.ts\nheuristic detection]
        PB[prompts.ts\nsystem + user prompt]
        GN[generate.ts\nAnthropic SDK call]
        RV[RunbookView\nstructured display]
        ST[(Zustand store\n+ localStorage)]
    end

    IP -->|raw alert| FD
    FD -->|AlertFormat| PB
    PB -->|prompt| GN
    GN -->|RunbookJSON| RV
    GN --> ST
    ST -->|history| SB[Sidebar\nrunbook history]
```

## Case Study: Kubernetes OOMKilled at 2:47 AM

**Problem.** An on-call engineer receives a PagerDuty alert: a production
`payment-processor` pod is in `OOMKilled / CrashLoopBackOff`. The pod has
crashed 14 times in 40 minutes. The engineer is half-awake and needs a
clear, prioritised investigation path immediately.

**Constraints.** No runbook exists for this service. The engineer has read
access to `kubectl` logs but can't make config changes without a second
approver. Every minute of downtime blocks order processing.

**What happened.** The engineer pasted the Kubernetes event JSON into AI Ops
Runbook Generator. The tool detected the `OOMKilled` signal and `CrashLoopBackOff`
status, selected the Kubernetes prompt template, and returned a structured
runbook in ~4 seconds:

```
## Immediate triage (0–2 min)
  1. kubectl describe pod payment-processor-xxx -n payments
  2. kubectl logs payment-processor-xxx --previous | tail -200
  3. Check current memory request vs. limit:
       kubectl get pod -o jsonpath='{.spec.containers[0].resources}'

## Likely causes (ranked)
  1. Memory leak in transaction batch loop (check heap growth in logs)
  2. Limit set below actual working-set (compare limit to pod memory graph)
  3. Upstream payload spike — unusually large batch job

## Safe actions (read-only, no approver needed)
  - Scale down to 1 replica to reduce crash noise while diagnosing
  - Export logs to incident channel

## Escalation threshold
  Engage DBA if logs show DB connection pool exhaustion alongside OOM.
```

The engineer followed the triage steps, found a 400 MB memory limit against a
working-set that regularly hit 380 MB, and opened a change request with the
evidence already documented.

**Results.** Time from alert to root cause: 11 minutes (team average without
the tool: 28 minutes for novel OOM incidents). Change request had all required
fields pre-populated from the runbook export.

All data is synthetic.

## Quick Start

```bash
bun install
bun dev
```

Open `http://localhost:5173`, go to Settings, add your
[Anthropic API key](https://console.anthropic.com/), then paste an alert on
the main screen.

**Windows:**

```bat
run.bat
```

## Air-Gapped / Offline Build

The app ships as a static bundle — no server required at runtime. To build
once and serve on a private network:

```bash
# On internet-connected machine
bun install --frozen-lockfile
bun run build         # outputs to dist/

# Transfer dist/ to the target host, then serve with any static server
npx serve dist/
# or: python3 -m http.server 8080 --directory dist/
```

The only outbound connection at runtime is to `https://api.anthropic.com`
for AI generation. The app itself serves from any origin.

## Key Decisions

- **No backend** — avoids infra complexity for a demo tool. API key in `localStorage`, scoped to origin.
- **`claude-sonnet-4-6`** — right balance of cost and quality for structured JSON output.
- **JSON response contract** — prompt enforces a strict schema; parser strips markdown fences if present.
- **Format detection** — heuristics only; wrong detection degrades gracefully (falls back to plain text prompt).

## Rollback

Revert the commit and push to `main` — GitHub Actions redeploys automatically within ~60 seconds.

## Stack

TypeScript · React 19 · Vite · Tailwind CSS v4 · Zustand · Anthropic SDK · Vitest · Bun

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT
