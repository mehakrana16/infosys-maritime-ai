# FreightQuote AI - Milestone 4: Docker, 200+ taught questions, Copilot tuning

Infosys Springboard Internship 7.0 - Batch 4. Team members and mentor: **(fill in)**

This folder packages the whole FreightQuote AI project in Docker. One command starts the app, the database, the knowledge base and the AI models. The AI mode follows your computer: **FULL**, **LITE** or **OFF**.

## Folder
| Item | What it is |
|---|---|
| `Dockerfile`, `docker-compose.yml`, `docker-compose.gpu.yml`, `entrypoint.sh`, `.env.example`, `requirements.txt`, `.dockerignore` | The Docker package |
| `app/` | The application code (the notebook cells as files) |
| `app/taught_m4.csv` / `taught_questions.csv` | The 233 taught questions of this milestone (question, answer, keywords) |
| `questions.csv` | The 233 test questions by topic, plus one rephrased wording of each |
| `tools/eval_copilot.py` | Measures answer rate and seconds per answer |
| `kb/` | Optional: put `synthetic_kb/all_chunks.jsonl` here (your RAG chunks) |
| `screenshots/`, `presentation/` | Your screenshots, the PPTX and the PDF |

## 1. Run it
Install Docker Desktop (Windows: turn on WSL2). Then, in this folder:
```bash
copy .env.example .env        # Windows (Mac/Linux: cp .env.example .env). Put tokens and secrets only here.
docker compose up -d --build  # first build downloads the libraries (10 to 20 minutes). The first start downloads the models once.
```
Open **http://localhost:8000**, sign in with a demo account, then **Admin -> System check**: it must show the AI mode, the model, the device and the precision.

| Mode | Command | Computer |
|---|---|---|
| auto (default) | `docker compose up -d --build` | entrypoint.sh reads the GPU memory and RAM and picks the mode |
| FULL | `docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d --build` | NVIDIA GPU with 12 GB or more (Qwen2.5 + NLLB-200, 16-bit) |
| LITE (GPU) | `AI_MODE=lite docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d` | NVIDIA GPU 4 to 11 GB (4-bit NF4) |
| LITE (CPU) | `AI_MODE=lite docker compose up -d` | CPU only, 16 GB RAM (Qwen2.5-3B GGUF Q4, translation off) |
| OFF | `AI_MODE=off docker compose up -d` | no GPU and less than 16 GB RAM (no AI models) |

On Windows PowerShell set the mode first: `$env:AI_MODE="lite"; docker compose up -d`. For an NVIDIA GPU install the latest driver; test with `docker run --rm --gpus all nvidia/cuda:12.1.1-base-ubuntu22.04 nvidia-smi`.

Useful commands: `docker compose ps`, `docker compose logs -f`, `docker stats`, `docker images`, `docker compose down` (keeps data), `docker compose down --volumes` (deletes database, chats, taught answers and the model cache).

**Wait about 20 seconds after the first start** before you use Teach Copilot: the app loads the taught questions in the background.

If a model does not fit, the app steps down FULL -> LITE -> OFF and never crashes. The Copilot always answers from taught answers, SQL, agents and the knowledge base.

## 2. Measured model load time, memory and speed
Fill the FULL and LITE rows on your own computer (ask the same 10 questions in each mode; note `docker stats` memory and the seconds per answer from `tools/eval_copilot.py --time 10`).

| Mode | Computer | Load time | Memory | Seconds per answer | Tokens per second |
|---|---|---|---|---|---|
| OFF (measured by the author of this package, no GPU, no AI models) | 4 GB RAM test machine | 3.8 s to healthy | about 350 MB | 0.03 s (taught, SQL and RAG answers) | - (no language model) |
| LITE | (fill in) | (fill in) | (fill in) | (fill in) | (fill in) |
| FULL | (fill in) | (fill in) | (fill in) | (fill in) | (fill in) |

For reference, from the optimisation notebooks: GPU 4-bit NF4 fitted both models in about 5.5 GB; on the CPU GGUF Q4 took 5.8 s against 22.2 s for torch FP32 (3.8x faster).

## 2b. One look for the whole app
The workspace pages (menu, dashboards, tables, buttons, charts) now use the same warm cream and slate-blue design as the login page (`app/static/style.css`, `app/static/app.js`, `app/blocks.py`). The layout and the menu are the same as Milestone 3.

## 3. The 233 taught questions
Added through `app/taught_m4.csv`, which the app loads at start (you can also import the same CSV in **Admin -> Teach Copilot -> Import**). Existing and edited answers are never overwritten. The counter shows **200 / 200** (the app also lists the real total, 310 with the 77 questions of Milestone 3).

| Topic | Minimum | Taught |
|---|---|---|
| Incoterms | 25 | 27 |
| Customs and HS codes | 25 | 25 |
| Shipping documents | 20 | 21 |
| Container and cargo types | 20 | 21 |
| Freight rates and surcharges | 25 | 25 |
| Demurrage and detention | 15 | 16 |
| Ports and congestion | 20 | 21 |
| Weather and route risk | 20 | 21 |
| Marine insurance | 15 | 16 |
| Trade finance | 15 | 16 |
| App and KPI definitions | 20 | 24 |
| **Total** | **220** | **233** |

Questions about live numbers ("which ports are most congested right now?") are not taught: they are answered from SQL.

## 4. Answer rate before and after
Measured with `tools/eval_copilot.py` (the same engine as "Test them now") in OFF mode. **Re-run it in your own Docker and write your numbers here.**

| Test | Before (Milestone 3: 77 taught, old matcher) | After (233 more taught + tuning) |
|---|---|---|
| The 233 questions as taught | 67.4% (66 unanswered, 10 weak) | **100%** (all 233 by the taught layer) |
| The same 233 questions, rephrased (used while tuning) | 54.1% | **93.6%** (204 by the taught layer) |
| 41 new rephrasings written after tuning (held out) | - | **92.7%** (26 by the taught layer, 10 by RAG; 20 of the 26 are the exact intended answer, 6 are a related one) |
| 20 live-data questions (must stay on SQL) | 85.0% | 85.0%, **0 captured by taught answers** |

Honest notes: the 93.6% set was used for tuning, so the held-out 92.7% is the fairer number. The rate counts a question as answered when the Copilot gives a relevant answer (not unanswered, not a "Weak match"); it does not prove every answer is correct, so keep doing the 20 spot checks.

**Honest before/after in Docker:** put `SKIP_TAUGHT_M4=1` in `.env`, run `docker compose up -d --force-recreate`, wait 20 s, run the test and name it *Before tuning*. Then set it to `0`, run `docker compose up -d --force-recreate` again (the data volume keeps the first run), wait 20 s and run the test again, name it *After tuning*.

**Evidence inside the app:** every "Test them now" run (Admin -> Teach Copilot) is saved with a name. Name the first runs **Before tuning** and the last ones **After tuning** (runs with the same name are added together, so 233 questions in 3 runs of up to 100 give one rate); Admin -> Copilot insights then shows the answer rate before, now, the change, a bar chart per run and a table of all runs. With the command line: `python tools/eval_copilot.py --csv questions.csv --col rephrased --label "Before tuning"`.

## 5. What was tuned (question, what went wrong, what changed, result)
| Question or group | What went wrong | What I changed | Result |
|---|---|---|---|
| Rephrased taught questions ("Why does a wrong HS code cause delay?") | The matcher compared only with the taught question (Jaccard 0.6), so rephrasings missed | `taught_match` in `copilot_pro.py`: coverage of the asked words by question + keywords, light stemming | 67.0% -> 78.1% |
| "Why are container seals used?", "What does FEU stand for?" | Filler words (used, mean, stand) lowered the match | Stop list of low-information words; only question-shaped sentences | 78.1% -> 94.0% |
| "Which customers are Platinum tier?" | A live data question got the definition of customer tiers | Live-number guard (how many, top 5, right now, which quotes are...), coverage 0.7, tier names removed from keywords | Live questions back on SQL (rate dipped to 91.8%) |
| 18 rows (reefer, FEU, chokepoints, UCP 600...) | Keywords missed the other wording | Added the missing words as keywords | 91.8% -> 100% on the tuning set |
| "What is a D/O in shipping?", "What does 3/3 original B/L mean?" | Offline test found wrong answers picked through generic words (shipping, original) | A match needs one distinctive word (in 5 or fewer taught rows) | Wrong matches 29 -> 13 of 233; held-out rate 92.7% |
| "Test them now" | Only 25 questions per run | `PROBE_MAX` (default 100) | 233 questions in 3 runs |
| First start | The first questions came before the taught CSV was loaded | Wait 20 s after the first start (documented) | - |

Features you can show in the demo: typo repair, follow-up questions ("and last week?"), a chart on request, small talk, and a question in Hindi (needs the translation model, so FULL or LITE on a GPU).

## 6. Problems and fixes
| Problem | Cause | Fix |
|---|---|---|
| 16-bit big model crashed a T4 in the GPU notebook | A 7B model does not fit in 15 GB | The model size follows the GPU memory (3B up to 22 GB), and FULL steps down to LITE |
| `exec format error` in the container | `entrypoint.sh` saved with Windows line endings | The Dockerfile removes the carriage returns |
| Models downloaded at every start | No cache volume | The `hf_cache` volume |
| Data lost after rebuild | Database inside the container | The `app_data` volume (`down --volumes` deletes it, plain `down` keeps it) |
| Tokens in the image | Secrets copied by mistake | `.env` is in `.dockerignore` and `.gitignore`; only `.env.example` goes to GitHub |

## 7. Before you push to GitHub
Clear the notebook outputs, keep `.env`, tokens, passwords and `.db` files out, add your screenshots, the PPTX and the PDF, and fill in the team members, the mentor name and the two blank rows of section 2.
