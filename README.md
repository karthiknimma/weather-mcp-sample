# Weather MCP Sample Project

![Architecture diagram: a LangGraph and Gemini client calling a FastMCP weather server over stdio](docs/architecture.png)

Python MCP practice project using `pip`/`venv`, `stdio` transport, OpenWeatherMap on the server, and LangGraph + Google Gemini on the client.

## Structure

```text
mcp-sample/
├── client/
│   └── weather_client.py  # LangGraph + Gemini MCP client
├── server/
│   └── weather_server.py  # FastMCP OpenWeatherMap server
├── .env                   # Local API keys (git-ignored)
├── .env.example           # Sample environment variables
├── .gitignore
├── requirements.txt       # Python dependencies
└── README.md
```

## Setup

Requires **Python 3.10+**.

```bash
cd /Users/vn58o1w/Documents/GitHub/mcp-sample
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Fill in your API keys in `.env` (already created from `.env.example`):

- `OPENWEATHERMAP_API_KEY` — used by `server/weather_server.py`
- `GOOGLE_GEMINI_API_KEY` — used by `client/weather_client.py`

## Running (stdio)

The client launches `server/weather_server.py` automatically as a local subprocess:

```bash
python client/weather_client.py
```

Available commands in the client prompt:

- `/prompts` — list available prompts from the server
- `/prompt compare_weather_prompt "London" "Paris"` — run a prompt

To inspect/debug the server independently with the MCP Inspector:

```bash
mcp dev server/weather_server.py
```
