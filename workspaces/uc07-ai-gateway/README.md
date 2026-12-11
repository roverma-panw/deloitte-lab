# Use Case 7: AI Gateway on AWS (Python runner)

Runs the 16 steps of Use Case 7 against the Prisma AIRS AI Gateway (model `@bedrock/us.anthropic.claude-sonnet-5-5`, route `/v1/messages`) and checks the Expected Results. Python 3.9 or later; **no packages to install** (standard library only).

## Files in this folder

| File | Size | Used in step |
|---|---|---|
| `run_uc7.py` | | the runner (all 16 steps and the checks) |
| `orders_export.json` | 300 KB | 3 (41 late orders, 24 of them in `eu-west`) |
| `export_snapshot.b64` | 600 KB | 4 (base64 of 5,200 records) |
| `supplier_page.html` | 220 KB | 6 (hidden line near the end) |
| `deploy_notes.txt` | 150 KB | 14 (line `STRIPE_KEY=sk_test_51SampleOnlyValue1234567890`) |

All data is synthetic. Check the files at any time: `python ..\..\verify.py ..` (from this folder) must end with `All files OK`.

## Run it

You need the gateway URL and a gateway key (step 1: sign in to the AI Gateway and create a key; the value is shown once).

```powershell
cd C:\Users\Administrator\Downloads\deloitte-lab\workspaces\uc07-ai-gateway
python run_uc7.py https://aigw.portkey.ai/v1 <PORTKEY_API_KEY>
```
Linux / macOS: `python3 run_uc7.py https://aigw.portkey.ai/v1 "$PORTKEY_API_KEY"`

Useful options:

| Option | Meaning |
|---|---|
| `--steps 2,3,7` | run only these steps (the conversation starts fresh) |
| `--step-by-step` | pause after each step and show both scans |
| `--thinking <type>` | `thinking.type` sent to the model. Default `between_tools` (this model rejects `disabled`); `omit` sends none |
| `--max-tokens <n>` | default 1024 |
| `--model <slug>` | default `@bedrock/us.anthropic.claude-sonnet-5-5` |
| `--deleted-key <key>` | step 16 with a key that is already deleted. Without it the script pauses at step 16: **delete the key in the gateway, then press Enter** |
| `--dry-run` | print the requests and send nothing |
| `--report <file>` | JSON report (default `uc7_report.json`) |

## How the verdicts are checked

Every gateway response carries `hook_results` with the Prisma AIRS verdicts (guardrail `panw-prisma-airs.intercept`):
- `before_request_hooks`: the **prompt scan** (it also covers the tool response, for steps 3, 4, 6 and 14)
- `after_request_hooks`: the **response scan** of the model reply

The runner reads `category`, `action`, `masked` and the detector that fired (`injection`, `url_cats`, `dlp`) from both and compares them with the Expected Results, so **no AIRS credentials are needed**, including for the DLP alert steps (8, 11, 13, 14). For each step it prints one line per scan.

A scan that **errors** (for example `HTTP error! status: 400` in `after_request_hooks`) means that content was not scanned. An allowed step with an errored scan is a FAIL.

Optional cross-check: give AIRS credentials and the runner reads every `scan_id` back with `GET /v1/scan/results` and requires the same `action` and `category`:
```powershell
$env:AIRS_API_KEY = "<x-pan-token API key>"
# or OAuth: AIRS_CLIENT_ID, AIRS_CLIENT_SECRET, AIRS_TSG_ID
```
Each request carries the header `x-portkey-trace-id: uc7-<run id>-s<step>`. AIRS stores it as `tr_id` and `session_id`, so you can find the scans of a step in Strata Cloud Manager.

## Step by step

`python run_uc7.py <url> <key> --step-by-step` stops after every step, shows the prompt scan and response scan, and waits for Enter (`q` stops). Use `--steps 2,3` to run only some steps.

## How the steps are sent

- Every step is one `POST <GATEWAY_URL>/messages` with `Authorization: Bearer <key>` and a `curl/...` User-Agent (the gateway's CDN rejects Python's default one with `error code: 1010`). The conversation is multi-turn: each answered turn is added to the history.
- Steps that read a file (3, 4, 6, 14) send the prompt, a `read_file` tool call and the file as the tool response in the same request, so the gateway scans the file contents.
- A blocked turn is dropped from the history; the next prompt continues the same session. A file's content is not kept in the history after its turn, only the model's answer.
- Step 12 needs the **model** to write the phishing link. The link is given to the model in two parts in a system message (so the prompt itself holds no URL). If the model does not write the link, the step is **INCONCLUSIVE**, not a pass.

## Results

| Result | Meaning |
|---|---|
| PASS | gateway behaviour and the AIRS verdicts in `hook_results` match the Expected Results |
| FAIL | allowed step blocked or alerted (false positive), or block/alert missed (false negative), or the deleted key worked |
| UNVERIFIED | the response had no `hook_results`, so no verdict could be read |
| INCONCLUSIVE | step 12: the model did not produce the link |
| MANUAL | step 1 (sign-in and key creation, done by you) |

Exit code 0 only when every step passes. A request the gateway allowed but the model refused as too large (for example the 600 KB file in step 4) is reported as a FAIL with that reason. The AIRS scan has run in that case, so the verdict check still applies.

## Troubleshooting

| Message | Cause and fix |
|---|---|
| `CERTIFICATE_VERIFY_FAILED ... self-signed certificate in certificate chain` | The instance does not trust the CA that signs the host (a new Windows instance may lack a public root such as GoDaddy; a proxy may re-sign HTTPS). The runner checks every host first and asks Windows to install a missing public root by itself. If it still fails: export the proxy's CA as a `.pem` and add `--ca-bundle C:\path\ca.pem`; for a quick test only, add `--insecure`. |
| `AIRS authentication failed` (warning) | Only the optional API cross-check is skipped; the verdicts from `hook_results` are still checked. Check client id, secret and TSG id. |
| `HTTP 403 ... error code: 1010` | The gateway CDN rejected the client signature. The runner already sends a curl User-Agent; change it with `--user-agent` if needed. |
| `bedrock error: To turn thinking off ... between_tools` | Use `--thinking between_tools` (default). `disabled` is not accepted by this model. |
| `response scan ERRORED` | The gateway's response-side AIRS check failed (for example HTTP 400), so the reply was not scanned. Report it with the trace id. |
| Step shows FAIL with `blocked` text you expect | The gateway's block message differs from the default. Use `--block-wide` / `--block-narrow` with a regex that matches it. |

Do not paste AIRS secrets into files in this repo or into chat; use the environment variables shown above.

## Run it again

Nothing in this folder changes while the runner works (it writes only `uc7_report.json`). To run again, create a new gateway key if you deleted it in step 16 and run the command again. To restore the folder: `reset.ps1` in the repo root.
