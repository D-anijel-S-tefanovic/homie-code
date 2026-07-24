# Homie-Code: Local Gen AI Pair Programming

Homie-Code transforms your JetBrains IDE and Terminal into a powerful, local-first Gen AI coding powerhouse. By leveraging Ollama and Aider, you retain full sovereignty over your code while gaining a productivity boost. 

## Why Homie-Code?

* **Total Data Sovereignty:** Your code never leaves your machine. No telemetry, no cloud APIs, and no third-party data tracking.
* **Zero Vendor Costs:** Built entirely on open-source technology. No subscription fees, no token costs - just your local hardware.
* **Coding-Optimized Performance:** Specifically architected for Apple Silicon (M2). We leverage local-first LLMs optimized for high-speed coding tasks, ensuring low latency without the "corporate bloat."

## How it Works

* **The Engine:** Ollama acts as your local, privacy-isolated inference server.
* **The Agent:** Aider acts as the autonomous "Intermediate Engineer" in your terminal, handling git-aware code edits and design patterns refactoring.
* **The IDE:** Use your favorite JetBrains IDE (IntelliJ, PyCharm, etc.) with Aider running in the Terminal tab-no plugins or proprietary middleware required.

---

## 1. Prerequisites (One-Time Setup)

Ensure your system has the required core runtimes installed:

```bash
# Install Ollama and Mise via Homebrew
brew install ollama mise

# Pull the lightweight model (optimized for 8GB RAM systems)
ollama pull qwen2.5-coder:3b
```

## 2. Project Bootstrap

Clone the repository and initialize the isolated local environment:

```bash
# 1. Clone the repository
git clone https://github.com/D-anijel-S-tefanovic/homie-code.git
cd homie-code

# 2. Bootstrap dependencies using Mise & UV
mise install
mise run install
```

## 3. Configuration Files

Maintain these three core files in your project root for full environment reproducibility.

### `mise.toml`
```toml
[tools]
python = "3.12"
uv = "latest"

[env]
_.python.venv = { path = ".venv", create = true }

[tasks]
install = { description = "Install dependencies", run = "uv pip install -r requirements.txt" }
```

### `requirements.txt`
```text
aider-chat
```

### `.gitignore`
```text
# Python & Virtual Environments
.venv/
venv/
__pycache__/
*.pyc

# Local Configs & Secrets
.mise.local.toml
.env.local
.secrets/

# IDE & System
.DS_Store
.idea/
.vscode/

# Tools & Logs
.aider*
.ollama/
*.log
```

## 4. Operational Workflow

### Step 1: Branch Isolation
Always work inside a dedicated feature branch to keep your main codebase clean:
```bash
git checkout -b dev-test-flow
```

### Step 2: AI Pair Programming (Aider)
Launch Aider using the lightweight 3b model to conserve system memory:
```bash
aider --model ollama_chat/qwen2.5-coder:3b
```

*Example prompt inside Aider:*
> Create two files: `config.py` with a placeholder API key and debug flag, and `math_utils.py` with a factorial calculation function.

Exit the session when finished: `/exit`

### Step 3: Code Audit (`coder.sh`)
Validate the generated code using your local script rather than asking the LLM to self-critique:
```bash
chmod +x coder.sh
./coder.sh config.py math_utils.py
```

## 5. Performance & RAM Optimization Reference

| Category | Technique | Command / Action | Why it works |
| :--- | :--- | :--- | :--- |
| **Ollama** | Model Management | `ollama ps` / `ollama stop <model>` | Unloads idle models to reclaim 4GB+ RAM. |
| **System** | Process Cleanup | Quit Slack, Discord, and Toolbox | Eliminates background Electron/Java overhead. |
| **Browser** | Tab Suspension | Use Auto Tab Discard extension / Safari | Prevents inactive browser tabs from thrashing swap memory. |
| **Diagnostics** | Memory Pressure | `top -o mem` | Monitors live RAM consumption and swap activity. |

## License

Licensed under the [Apache-2.0 License](LICENSE).
