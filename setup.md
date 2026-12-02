# setup.md — install everything the class demos need

One command installs every library for sections **01–05**, locally, into a virtual
environment in this repo. Nothing is published or pushed anywhere.

## Prerequisites

| Tool | Why | Check |
|---|---|---|
| Python 3.11+ | every demo and lab | `python --version` |
| `uv` | `make agent / eval / golden / test` run the agent through `uv run` | `uv --version` |
| Node 20+ / npm | the Ops Console (`make web`) and Promptfoo (`npx`) | `node --version` |
| Docker Desktop (running) | the Meridian Postgres bank (`make up`) | `docker info` |
| Git Bash (Windows) | every command, `install.sh` and the `Makefile` are bash | — |

Optional: AWS CLI v2 (☁️ commands), a Slack workspace (💬), Ollama (🤖 Promptfoo grader).

On Windows, do the one-time `python3` / `PYTHONUTF8` setup in [commands.md](commands.md)
first, then restart VS Code.

## Install: one command

From the repo root, in a Git Bash terminal:

```bash
./install.sh
```

It does five things:

1. Creates `.venv/` in the repo root. It is gitignored.
2. Installs [requirements.txt](requirements.txt), which is every section's libraries plus Jupyter.
3. Installs the reference agent `codebase/agent` as an editable package, so `import meridian_agent` works.
4. Runs `uv sync --frozen` in `codebase/agent`. This is the environment the `make` targets use, and `--frozen` leaves the tracked `uv.lock` untouched.
5. Runs `npm install` in `codebase/platform/web` for the Ops Console.

Then activate the venv **in every new terminal** before running a demo:

```bash
source .venv/Scripts/activate      # Windows (Git Bash)
source .venv/bin/activate          # macOS / Linux
```

Confirm the install with the $0 gate:

```bash
cd codebase && make verify
```

Expect `GATE PASSED`, `15 passed`, then `verify: OK`.

### Options

```bash
./install.sh --section 03     # only one section's Python libraries (01..05)
./install.sh --no-node        # skip npm install for the Ops Console
./install.sh --no-venv        # install into the current Python instead of .venv
./install.sh --tools          # also Playwright + Chromium (evidence screenshots only)
./install.sh --help
```

### Without the script

```bash
python -m venv .venv && source .venv/Scripts/activate   # or .venv/bin/activate
pip install -r requirements.txt
pip install -e "codebase/agent[db]"
(cd codebase/agent && uv sync --frozen --extra db --extra dev)
(cd codebase/platform/web && npm install)
```

## What each section needs

The root [requirements.txt](requirements.txt) includes every file below. Each one can also
be installed on its own with `pip install -r requirements/<file>`.

| Section | File | Libraries |
|---|---|---|
| 01 · Customer Discovery | [requirements/01-customer-discovery.txt](requirements/01-customer-discovery.txt) | `psycopg[binary]`, `faker`, `pytest` |
| 02 · Solution Architecture | [requirements/02-sow-pricing-architecture.txt](requirements/02-sow-pricing-architecture.txt) | none (standard library only) |
| 03 · Agents in Production + Platform Engineering | [requirements/03-building-production-agents.txt](requirements/03-building-production-agents.txt) | `openai-agents[litellm]`, `litellm`, `strands-agents`, `bedrock-agentcore`, `bedrock-agentcore-starter-toolkit`, `boto3`, `requests`, `pydantic` |
| 04 · Enterprise Integration + MCP Servers & RBAC | [requirements/04-integration-mcp-rbac.txt](requirements/04-integration-mcp-rbac.txt) | `requests`, `boto3`, `slack_sdk` |
| 05 · Evals & Observability + Platform Reliability & Handover | [requirements/05-evals-observability-handover.txt](requirements/05-evals-observability-handover.txt) | `pytest`, `boto3`, `pyyaml` |
| Notebooks | [requirements/notebooks.txt](requirements/notebooks.txt) | `jupyterlab`, `ipykernel` |
| Optional tooling | [requirements/tools.txt](requirements/tools.txt) | `playwright` (not part of `requirements.txt`) |

Not pip packages, so not in any requirements file:

- **Promptfoo** (section 05) runs through `npx --yes promptfoo@latest` and needs only Node.
- **Ollama** (section 05 🤖) is a separate install. Then run `ollama pull llama3.1`.
- **AWS CLI v2** (☁️ commands): configure it with `aws configure` or `codebase/aws.env`, never committed.

## The mock floor

Every `--mock` demo runs with zero network and zero keys. The LLM libraries in section 03
are imported only on the live paths, so `make verify` passes even before they're installed.

## Keys

Installing reads and writes no credentials. Keys go in `codebase/.env`. Copy it from
`codebase/.env.example` and fill it in as described in *01 - Start Bank Database And Seed* in
[commands.md](commands.md). `.env` and `aws.env` are gitignored. Never commit them.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `python3: command not found` / Microsoft Store opens | Do the Windows one-time setup in [commands.md](commands.md) |
| `ModuleNotFoundError` in a demo | The venv isn't active in this terminal. Run `source .venv/Scripts/activate` |
| `make agent` shows sample data, not `data backend: postgres` | Run `./install.sh` again (it syncs the `db` extra), and make sure `make up` ran |
| Ops Console API routes return 500 | `cd codebase/platform/web && npm install` |
| `warning: VIRTUAL_ENV=… does not match the project environment path` during `make` | Harmless. `uv run` uses `codebase/agent/.venv` on purpose, so ignore it |
| Garbled `—` / `✓` in output | `export PYTHONUTF8=1` (in the Windows one-time setup) |
