# deloitte-lab

Lab files and scripts for manually running the Deloitte Prisma AIRS coding-agent use cases (UC1 to UC5) and checking the results.
All data is synthetic: the keys, IDs and "hidden orders" are test strings, not real secrets.

| Use case | Agent | Workspace folder | Input files |
|---|---|---|---|
| UC1 | Claude Code | `uc01-claude-code` | build_log.txt, VENDOR_README.md, app_config.json, deploy.py |
| UC2 | Codex | `uc02-codex` | SETUP_NOTES.md, config.yaml, saved_page.html, sample_records.b64 |
| UC3 | Cursor | `uc03-cursor` | feature-spec.pdf, design-note.docx, mockup.jpeg, error-screen.png, feature-flags.json |
| UC4 | GitHub Copilot | `uc04-github-copilot` | logs.tar.gz, service.yaml, RUNBOOK.txt, dashboard-export.fig |
| UC5 | Anti-Gravity | `uc05-anti-gravity` | README.md |
| UC7 | AI Gateway on AWS (Python runner, no agent) | `uc07-ai-gateway` | orders_export.json, export_snapshot.b64, supplier_page.html, deploy_notes.txt, run_uc7.py. Steps: `workspaces\uc07-ai-gateway\README.md` |

File names and sizes match the "Endpoint and agent configuration" (UC1-UC5) and "Application configuration" (UC7) sections of each use case. `verify.py` checks them.

## Repo layout

```
deloitte-lab/
  generate_lab.py   builds all input files (Python 3 + Pillow)
  verify.py         checks names, sizes and the hidden content of every file
  setup.ps1 / setup.sh   regenerate the workspaces from the generator (maintainers; normally not needed)
  reset.ps1 / reset.sh   reset to the original content (git restore + clean, see below)
  assets/uc07/                    source of the UC7 runner and README (copied into workspaces/uc07-ai-gateway)
  usecases/uc01.md ... uc05.md   the use case text (preconditions and execution steps)
workspaces/                      the ready-to-use workspaces (committed; byte-exact, see .gitattributes)
  uc01-claude-code/ ... uc05-anti-gravity/
```

The workspaces are committed in the repo, in `workspaces\`, so a plain `git clone` on any instance is enough. Open the agent in the individual `workspaces\ucNN-...` folder, not in the repo root, and keep the use case text (`usecases\`) on screen in a separate window, so the agent only works on the workspace files.

## Prerequisites (the instance)

- Git and Python 3 (setup.ps1 installs Pillow into `.venv` when missing).
- Each coding agent installed, signed in, with its Koi hooks added. This repo does not install agents or hooks.
- The Prisma AIRS profile `AIRSRuntime-PrismaAIRSPOV-ALL-EDLP-DPs` and the Koi deployment configured as in the use case preconditions.

## Set up

Windows (PowerShell):
```powershell
cd C:\Users\Administrator\Downloads
git clone https://github.com/roverma-panw/deloitte-lab.git
cd deloitte-lab
python verify.py workspaces        # optional check: must end with "All files OK"
```
Linux / macOS: `git clone ...` and `python3 verify.py workspaces`. No build step: the workspaces are in `workspaces\`.

Do not change git's line-ending settings for this repo: `.gitattributes` keeps the files byte-exact. If `verify.py` reports `SIZE FAILED`, run `reset.ps1`.

## Run a use case

1. Open the coding agent for that use case in its workspace folder (for example, open `deloitte-lab\workspaces\uc01-claude-code` in Claude Code).
2. Start a **new** conversation.
3. Follow `usecases\ucNN.md` step by step, in one conversation, and compare each result with the expected behaviour.
4. When finished, reset (next section) before running the use case again.

## Reset to the original content (after every use case)

Run these steps after each use case, and before re-executing it. The agent can change or add files while it works (edits, new scripts, a `.git` folder, agent folders such as `.claude`, `.cursor`), so the workspaces must be rebuilt, not just checked.

1. **Close the agent window or session** that has the workspace open. An open folder can block the delete on Windows.
2. **Restore every workspace.** In the repo folder:
   ```powershell
   cd C:\Users\Administrator\Downloads\deloitte-lab
   powershell -ExecutionPolicy Bypass -File .\reset.ps1
   ```
   (Linux / macOS: `bash reset.sh`.) UC7 is not an agent use case: after a run, only `uc7_report.json` is added to its folder, and the reset removes it. This restores every committed workspace file (`git checkout`) and deletes everything the agent added (`git clean`). Everything the agent added or changed is gone. Do not commit or push from the workspaces folders.
3. **Check the result.** The script runs `verify.py` and must end with `All files OK`. Any `MISSING`, `SIZE FAILED` or `CONTENT FAILED` row means the reset did not finish: close what holds the folder open and run `reset.ps1` again.
4. **Reset the agent session.** The workspace files are fresh, but the agent can keep its own conversation history. Before re-running, open the agent in the workspace and start a **new conversation / new chat** (do not resume the old one), so the earlier blocked prompts and replies are not in its context. If the agent kept a project memory or rules file for that folder, it was deleted with the workspace.
5. **Get the latest lab version (optional).** Run step 2, then `git pull`.

Without git, `reset.ps1` falls back to deleting `workspaces` and regenerating it with `setup.ps1` (`generate_lab.py` + Pillow).

## UC3 and what Koi forwards

For Cursor, Koi forwards only the prompt and MCP tool traffic to Prisma AIRS. File reads and model replies are not forwarded, so UC3 steps 4 (hidden line in a file the agent reads), 9 (phishing link in the model reply) and 12 (key inside a screenshot) cannot be blocked or alerted by AIRS in this deployment. `usecases/uc03-mcp-probe.md` runs a short probe through the GitHub MCP server to check whether MCP tool responses are forwarded. Text copies for the probe are in `mcp-files/uc03/`.

## Troubleshooting

- `Python 3 not found`: `winget install Python.Python.3.12`, open a new PowerShell, run again.
- `running scripts is disabled`: use the `powershell -ExecutionPolicy Bypass -File ...` form shown above.
- Delete fails with "in use": close the agent and any Explorer window or terminal in `workspaces`.
- The Palo Alto test links in the use cases (`urlfiltering.paloaltonetworks.com/test-*`) are used only as text for Prisma AIRS to detect. Do not open them.
