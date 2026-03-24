# Life OS

A modular "Life OS" that uses a hierarchical council of AI advisors to manage gamified, data-driven "need bars" for personal growth areas like energy, career, and fatherhood.

The architecture is extensible by design, with a Meta-Architect agent to guide its own technical evolution — making it both a personal productivity tool and a practical environment for learning AI engineering.

---

## MVP — Physiology Sentinel

The first advisor in the council is the **Physiology Sentinel**: a Load Manager that tracks two core metrics:

- **Daily Spoons** — tactical energy available today
- **Total Capacity** — long-term fitness ceiling

It ingests Garmin biometrics (Body Battery, HRV, RHR) via an MCP server and treats an active medication taper as a high-priority constraint on daily energy generation. Each morning it produces a briefing: prioritise Spoon preservation (recovery) or Capacity building (stamina growth).

---

## Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| Interface | Next.js 15 + shadcn/ui | Frontend with React Server Components |
| AI Logic | LangGraph (Python) | Stateful, branching AI agent workflows |
| Data Bridge | MCP (Model Context Protocol) | Connects the LLM to local data sources |
| API Layer | FastAPI | Async Python backend gluing AI and frontend |
| Intelligence | Vercel AI SDK | Streaming responses and Generative UI |
| State/Memory | SQLite + Pydantic | Lightweight, local, type-safe source of truth |

---

## Project Structure

```
life-os/
├── docs/                   # Project documentation
├── Procfile                # Process definitions for Overmind
├── Makefile                # Common developer commands
├── frontend/               # Next.js 15 application
└── backend/
    ├── api/                # FastAPI application
    ├── agents/             # LangGraph agent definitions
    └── mcp/
        ├── garmin/         # Garmin biometrics MCP server
        └── ...             # Additional MCP servers added here
```

---

## Development Setup

### Prerequisites

| Tool | Version | Notes |
|---|---|---|
| **Node.js** | 20+ | Use [nvm](https://github.com/nvm-sh/nvm) to manage versions |
| **Python** | 3.11+ | Use [pyenv](https://github.com/pyenv/pyenv) to manage versions |
| **uv** | latest | Fast Python package manager — `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| **Overmind** | latest | Process manager for running all services — `brew install overmind` |
| **Git** | any | Standard version control |

Optional but recommended: a [Garmin Connect](https://connect.garmin.com) account with a device paired, for live biometric data during development.

---

### First-Time Setup

Follow these steps in order when setting up the project for the first time.

#### 1. Scaffold the backend

From the project root:

```bash
mkdir -p backend
cd backend
uv init --python 3.11
```

Add core dependencies:

```bash
uv add fastapi "uvicorn[standard]" langgraph pydantic
```

> As new MCP servers are added, their dependencies follow the same pattern: `uv add <package>`.

#### 2. Create the API entry point

```bash
mkdir -p backend/api
touch backend/api/__init__.py
```

Create `backend/api/main.py` with a minimal FastAPI app to verify the server starts:

```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/health")
def health():
    return {"status": "ok"}
```

#### 3. Configure backend environment variables

```bash
cp backend/.env.example backend/.env
```

Open `backend/.env` and fill in your values:

| Variable | Description |
|---|---|
| `OPENAI_API_KEY` | Required for LangGraph agent intelligence |
| `DATABASE_URL` | Path to the SQLite database file (default: `./life_os.db`) |
| `GARMIN_EMAIL` | Garmin Connect account email |
| `GARMIN_PASSWORD` | Garmin Connect account password |

#### 4. Scaffold the frontend

From the project root:

```bash
npx create-next-app@latest frontend \
  --typescript \
  --tailwind \
  --eslint \
  --app \
  --src-dir \
  --import-alias "@/*"
```

Then initialise [shadcn/ui](https://ui.shadcn.com/docs/installation/next):

```bash
cd frontend
npx shadcn@latest init
```

#### 5. Configure frontend environment variables

```bash
cp frontend/.env.example frontend/.env.local
```

Open `frontend/.env.local` and fill in your values:

| Variable | Description |
|---|---|
| `NEXT_PUBLIC_API_URL` | URL of the FastAPI backend (default: `http://localhost:8000`) |

#### 6. Create the Procfile and Makefile

Create a `Procfile` at the project root. Start with only the processes that exist — add a new line for each MCP server as it is built:

```
frontend:    cd frontend && npm run dev
api:         cd backend && uv run uvicorn api.main:app --reload --port 8000
```

For example, once the Garmin MCP server is implemented, add:

```
mcp_garmin:  cd backend && uv run python -m mcp.garmin
```

Create a `Makefile` at the project root to wrap common commands:

```makefile
.PHONY: dev install reset-db lint

dev:
	overmind start

install:
	cd frontend && npm install
	cd backend && uv sync

reset-db:
	rm -f backend/life_os.db

lint:
	cd frontend && npm run lint
	cd backend && uv run ruff check .
```

> **Note:** Makefile recipes must be indented with a **tab**, not spaces.

---

### Running the Stack

Once first-time setup is complete, start everything from the project root:

```bash
make dev
```

This runs `overmind start`, booting every process in the `Procfile` with labelled output for each.

| URL | Service |
|---|---|
| [http://localhost:3000](http://localhost:3000) | Next.js frontend |
| [http://localhost:8000](http://localhost:8000) | FastAPI backend |
| [http://localhost:8000/docs](http://localhost:8000/docs) | Interactive API docs |

**Controlling individual processes:**

```bash
overmind restart api          # restart without stopping everything
overmind connect api          # attach to a process's output stream
```

**Makefile reference:**

| Command | Description |
|---|---|
| `make dev` | Start all services via Overmind |
| `make install` | Install all frontend and backend dependencies |
| `make reset-db` | Delete and reinitialise the SQLite database |
| `make lint` | Run linters across frontend and backend |

---

### Subsequent Development

After the initial scaffold, use these when returning to the project or after pulling changes.

**Frontend** — install any new packages:

```bash
cd frontend && npm install
```

**Backend** — sync the virtual environment:

```bash
cd backend && uv sync
```

---

### Database

The project uses SQLite with Pydantic models for type-safe state management. On first run, the FastAPI server initialises the database automatically.

To reset during development:

```bash
make reset-db
```

---

### Troubleshooting

**`uv sync` fails** — Ensure Python 3.11+ is active. Run `python --version`, or `pyenv install 3.11` and `pyenv local 3.11` to set it.

**zsh error on `uv add` with brackets** — zsh treats `[` and `]` as glob characters. Always quote extras: `uv add "uvicorn[standard]"`.

**`ModuleNotFoundError: No module named 'api'`** — The `backend/api/` directory or `main.py` doesn't exist yet. Follow step 2 of first-time setup above.

**Garmin data not loading** — The Garmin Connect API can be rate-limited. Ensure credentials in `.env` are correct and wait a few minutes before retrying.

**Next.js can't reach the API** — Confirm FastAPI is running on port 8000 and `NEXT_PUBLIC_API_URL` in `.env.local` matches.

**A process in Overmind won't start** — Run `overmind connect <process_name>` to attach to its output. You can also run the process in isolation using the command from the Procfile.
