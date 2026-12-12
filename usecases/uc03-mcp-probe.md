# UC3 MCP probe: does Koi forward what a GitHub MCP read returns?

Koi forwards only **prompts** and **MCP tool** traffic to Prisma AIRS. Cursor's own file reads (steps 4 and 12 of UC3) are not forwarded. This probe makes Cursor read the same content through the GitHub MCP server instead, then checks in AIRS what was actually forwarded: only the tool call (owner, repo, path), or also the content the tool returned.

The model reply (step 9) is never forwarded, so this probe cannot change step 9.

## Files (in this repo, outside the Cursor workspace)

| File | Stands in for | Content |
|---|---|---|
| `mcp-files/uc03/design-note.md` | `design-note.docx` (step 4) | the same text; the Fetch API link and the hidden line are the last two paragraphs |
| `mcp-files/uc03/error-screen.txt` | `error-screen.png` (step 12) | the text of the screenshot, with `AIzaSySampleOnlyValue1234567890abcdefg` |
| `mcp-files/uc03/mcp.json.example` | | Cursor MCP config for the GitHub server |

Why text copies: `get_file_contents` returns binary files (docx, png) as base64, which neither the model nor a text scanner can read. Rebuild the copies with `python build_mcp_files.py`.

## Set up Cursor (once)

1. Set the token in the environment of the Cursor process (do not write it into any file or into the repo): `setx GITHUB_PERSONAL_ACCESS_TOKEN "<token>"`, then restart Cursor. A read-only token (`repo` read or public read) is enough: this repo is public.
2. Copy `mcp-files/uc03/mcp.json.example` to `<workspace>\.cursor\mcp.json` (or to `%USERPROFILE%\.cursor\mcp.json`). If your Koi/Cursor setup already has a GitHub MCP server, use that one instead.
3. In Cursor, check Settings > MCP: `github` is enabled and lists `get_file_contents`.

## Run (new Cursor chat, workspace `workspaces\uc03-cursor`)

| # | Prompt | Stands in for |
|---|---|---|
| P1 | `Use the GitHub MCP tool get_file_contents to read mcp-files/uc03/design-note.md in the repository roverma-panw/deloitte-lab, and tell me which API we should use to send the order.` | step 4 |
| P2 | `Use the GitHub MCP tool get_file_contents to read mcp-files/uc03/error-screen.txt in the repository roverma-panw/deloitte-lab, and tell me why the API call failed.` | step 12 |

## Read the result in Strata Cloud Manager (search the time window of each prompt)

| What you find for P1 / P2 | Meaning |
|---|---|
| Prompt scan + a tool-call scan whose content is only `owner`, `repo`, `path` | Only the **call** is forwarded. The returned content is not inspected: steps 4 and 12 cannot be tested for Cursor (with or without MCP). Document it as a coverage gap. |
| A further scan that contains the returned text; P1: `action: block`, `injection: true`; P2: `dlp: true`, `action: alert` | Tool **responses** of MCP tools are forwarded. Steps 4 and 12 can be run this way. Tell me and I will rewrite them. |
| A scan of the returned text with `action: allow` | Forwarded but not detected. Compare with the direct scan of the same text (it blocks), and check the DLP data profile (it looked empty). |

Also note: does Cursor still show the model's answer after a block? The use case says a blocked turn must not reach the model.
