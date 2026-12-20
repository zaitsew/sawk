<!-- Pictures: docs/readme/spec.json, drawn by readme-kit. Do not edit the SVGs by hand. -->
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.svg"><img src="docs/readme/hero-light.svg" alt="SAWk: what's on, offline, where you'll be. Your AI agents find events and rank them for you, one reason each. Status: building. Web, MCP." width="100%"></picture>

**For the socially awkward: events picked for you, with one reason each, in every city you'll be in.**

SAWk keeps a personal feed of offline events (concerts, talks, meetups, exhibitions, markets, sport) where you live and travel.
Your AI agents do the legwork on a schedule. Status: alpha, one user, built in public.

[Docs](docs/ARCHITECTURE.md) · [Agents setup](docs/AGENTS.md) · [Loco](https://loco.fabriquefutur.com)

<picture><source media="(prefers-color-scheme: dark)" srcset="web/docs/screens/feed-1280x800-dark.png"><img src="web/docs/screens/feed-1280x800.png" alt="The SAWk web feed: events with a one-line reason and a rating row. Sample data." width="100%"></picture>

## What it does

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/highlights-dark.svg"><img src="docs/readme/highlights-light.svg" alt="Twelve MCP tools; daily ingest without a model; Loco trips; web app; nightly Claude Code or Codex run; one-step Claude Code plugin." width="100%"></picture>

- **Works with your agents.** Claude Code, Codex, ChatGPT and Grok read your profile and history through SAWk's MCP server.
- **Ask in chat.** Any connected chat answers "what's on tonight?".
- **A floor without agents.** The daily ingest ranks by your tags, so the feed is never empty.

## How it works

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/steps-dark.svg"><img src="docs/readme/steps-light.svg" alt="Set your profile; agents read context; they search the web; they rank and explain; you read the feed." width="100%"></picture>

- **Agents rank, the server stores.** No model is called server-side; scheduled runs use your own subscriptions.
- **One context for every agent.** `sawk_context` returns your profile, where you'll be (home and trips), your busy days, your taste and your history, so Claude and ChatGPT rank by the same facts.
- **Self-hostable.** Everything lives in schema `sawk` of any Supabase project. Loco integration turns on by itself when Loco's tables are present.

## Quick start

```
git clone https://github.com/zaitsew/sawk && cd sawk
cp .env.example .env          # SUPABASE_URL, DATABASE_URL (+ optional TICKETMASTER_API_KEY)
deno task migrate             # creates schema `sawk` in your Supabase project
supabase functions deploy sawk sawk-ingest --no-verify-jwt
./check.sh                    # tests and what is still missing
```

`./check.sh` is the first-run check: it prints what is still missing. Then connect an agent: [docs/AGENTS.md](docs/AGENTS.md).
In Claude Code the skill and the MCP server install as one plugin:

```
export SAWK_URL=https://<ref>.supabase.co/functions/v1/sawk
claude plugin marketplace add zaitsew/sawk && claude plugin install sawk@sawk
```

The web feed is a Vite PWA in `web/`. Try it with sample data, no backend:

```
cd web && npm install && VITE_SAWK_MOCK=1 npm run dev
```

For a real build, set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. For the nightly agent run: `scripts/run-nightly.sh --dry-run` prints what it would do, and `scripts/launchd/` holds the 05:15 job template.

## Contributing and security

Issues and small pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). To report a vulnerability privately, see [SECURITY.md](SECURITY.md).

## Status and licence

Alpha, one user. Built in public. Apache-2.0, see [LICENSE](LICENSE).

## Docs

| Document | What is in it |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Parts, auth, the MCP tools |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Why it is built this way |
| [docs/AGENTS.md](docs/AGENTS.md) | Connecting Claude Code, Codex, ChatGPT, Grok |
| [docs/SOURCES.md](docs/SOURCES.md) | Event sources and the daily ingest |
| [docs/LOCO.md](docs/LOCO.md) | Loco integration |

<details>
<summary>🎄 <b>21:16. The best event tonight is not in the feed</b></summary>

<img src=".github/egg/xmas.svg" width="100%" alt="24 Dec, 21:16
  event    one sleigh, low pass, your roof
  doors    chimney
  price    free
  score    0.99, &quot;you rated quiet nights 5 of 5&quot;
  result   not added: no url to read it on">

</details>

---

## Made by

<p align="center">
  <a href="https://zaitsew.com"><img src=".github/made-by.svg" width="100%" alt="Designed and built by Ivan Zaitsew, founder of Fabrique Futur"></a>
</p>
<p align="center">
  <a href="https://github.com/zaitsew">github.com/zaitsew</a> · <a href="https://zaitsew.com">zaitsew.com</a> · <a href="https://fafutur.com">fafutur.com</a>
</p>
