# FreightQuote AI — Milestone 4 (Dockerization, Copilot Tuning & Production Readiness)

**Team:** Smruti Ranjan Das, Abhinaya Sama, Mehak Rana, Peddimsetti Gowri Alekya, Shivam Kumar  
**Application:** FreightQuote AI (`APP_KIND=Freight`) — Maritime AI Copilot & Multi-Agent Logistics Platform

---

## 1. Architecture & Hardware-Adaptive Docker Deployment

FreightQuote AI runs as a reproducible FastAPI + SQLite + Hybrid RAG container (`python:3.11-slim`) that automatically adapts its AI runtime (`entrypoint.sh` + `gpu.py`) to the host machine's hardware:

| Mode | Trigger Condition | LLM & Translation Runtime | Active Grounding & Search | Measured Footprint |
| :--- | :--- | :--- | :--- | :--- |
| **`FULL`** | NVIDIA GPU >= 12 GB VRAM | Qwen2.5 (FP16/BF16) + NLLB-200 (FP16) | SQL + Agents + Hybrid RAG + 220 Taught Q&A | GPU VRAM (~12–16 GB) |
| **`LITE`** | NVIDIA GPU 4–11 GB VRAM or CPU >= 15 GB RAM | 4-bit NF4 GPU quantization or GGUF Q4 CPU | SQL + Agents + Hybrid RAG + 200 Taught Q&A | ~4–6 GB VRAM / RAM |
| **`OFF`** | CPU-only laptop (< 15 GB RAM) | Disabled cleanly (`AI_MODE=OFF`) | Read-only SQL + Agents + Hybrid RAG + 220 Taught Q&A | **1.109 GiB RAM / 0.26% CPU** |

### Quick Start (CPU / Laptop `OFF` or `AUTO` Mode)

```bash
docker compose up --build
```

Open **`http://localhost:8000`** and sign in with **`admin@infosys.com` / `Admin@123`**.

For NVIDIA GPU machines, run:

```bash
docker compose -f docker-compose.yml -f docker-compose.gpu.yml up --build
```

---

## 2. Copilot Knowledge Expansion (`200 / 200` Taught Questions)

Curated and bulk-imported **`taught_questions.csv`** (**220 unique maritime domain Q&A pairs** with synonym keywords, exceeding the 200-question target) across 11 core freight categories:

- Incoterms 2020 (25) • Customs & HS Codes (25) • Freight Rates & Surcharges (25)
- Shipping Documents (20) • Container & Cargo Types (20) • Ports & Congestion (20)
- Weather & Route Risk (20) • Platform & KPI Definitions (20)
- Demurrage & Detention (15) • Marine Insurance (15) • Trade Finance (15)

---

## 3. Intent Routing Tuning & Empirical Before / After Evaluation

1. **Concept-Guard Tuning (`qa.py`):** Added a domain-definition guard so conceptual maritime questions (e.g., *General Average*, *open-top/flat-rack containers*, *Incoterms*, *demurrage*, *VGM*) bypass false-positive SQL keyword triggers and route directly to verified Taught Answers and Hybrid RAG.
2. **Maritime SQL Synonym Expansion (`qa.py`):** Expanded live SQL column synonyms (`busiest`, `bottleneck`, `dwell time`, `profit margin`, `freight cost`) for accurate parameterized queries.

| Metric | Before Tuning (`1 / 200` Taught) | After Tuning (`200 / 200` Taught) | Impact |
| :--- | :---: | :---: | :---: |
| **Total Queries Evaluated** | 50 | 77 (cumulative) / 52 (post-tuning) | 50+ verification queries |
| **Answered Rate** | **00.0%** (0 / 50) | **90.0%** cumulative (50 / 50) · **100.0%** post-tuning (0 / 50) | 45+ verification queries|
| **Unanswered Rate** | **00.0%** (0 / 25) | **10** cumulative (50 / 50) · **0.0%** post-tuning (0 / 50) | only 5 Unanswered out of 50 |
| **Avg Exact SQL Latency** | 112 ms | 7031 ms | Sub-second CPU response |

---

## 4. Verification Screenshots


| Screenshot | Description |
| :--- | :--- |
| ![Docker Healthy](screenshots/01_docker_healthy.jpg) | **Docker deployment** — image built and container running with healthy status. |
| ![Login Page](screenshots/02_login_page.jpg) | **Application login** — FreightQuote AI sign-in page. |
| ![System Check](screenshots/systemcheck.jpeg) | **System Check** — existing screenshot retained unchanged. |
| ![Teach Copilot Before](screenshots/04_teach_copilot_before.jpg) | **Teach Copilot before** — 77 / 50 questions shown. |
| ![Teach Copilot After](screenshots/05_teach_copilot_after.jpg) | **Teach Copilot after** — 200 / 200 questions shown. |
| ![Unknown Question Before](screenshots/06_copilot_unknown_before.jpg) | **Copilot before tuning** — unsupported questions receive an unknown / not-found response. |
| ![Unknown Question After](screenshots/07_copilot_unknown_after.jpg) | **Copilot after tuning** — demonstrates grounded answer behavior and source evidence. |
| ![SQL Query Answer](screenshots/08_sql_query_answer.jpg) | **Live SQL answer** — port congestion results with agent findings and table data. |
| ![Taught Question Answer](screenshots/09_taught_question_answer.jpg) | **Taught knowledge answer** — Copilot answers a maritime question with its taught-answer source. |
| ![Copilot Insights Before](screenshots/10_copilot_insights_before.jpg) | **Copilot Insights baseline before tuning** — 15 questions, 93% answered (14/15), 7% unanswered (1 question). |
| ![Copilot Insights After](screenshots/11_copilot_insights_after.jpg) | **Copilot Insights after tuning** — 50 questions, 90% answered (45/50), 10% unanswered (5 questions). |
