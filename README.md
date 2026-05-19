# 🌤️ Monte Carlo Weather Forecast Simulator (Elixir & Python)

A high-performance, cross-language application for statistical weather forecasting. The system integrates **Elixir** (for concurrency, supervision trees, GenServer state caching, and the Cowboy-hosted Web Dashboard) with **Python** (for running the heavy Monte Carlo random walk simulations).

---

## 🏗️ Architecture Overview

The system is built on a modular, decoupled architecture where Elixir acts as the supervisor, coordinator, and user-facing layer, while Python acts as the pure statistical execution engine.

```mermaid
graph TD
    UI[Interactive Dark Dashboard] -- REST API --> Router[WeatherSim.Router]
    Router -- Synch Call --> Server[WeatherServer GenServer]
    Server -- API Request --> OpenMeteo[Open-Meteo Public API]
    Server -- OS Process (System.cmd) --> PythonEngine[Python Monte Carlo Engine]
    PythonEngine -- JSON Output --> Server
    Server -- Cache & Prepend History --> Server
    Server -- Reply --> Router
    Router -- Render JSON --> UI
```

---

## 🌟 Key Features

1.  **🚀 Dynamic Code Generation (Elixir Macros)**: Dynamically compiles independent forecast functions (e.g. `WeatherSim.sofia/1`, `WeatherSim.plovdiv/1`, `WeatherSim.bucharest/1`) at compile-time for **all 28 Bulgarian region capitals** and **6 neighboring capitals** (Romania, Serbia, Greece, Turkey, North Macedonia, Kosovo).
2.  **🛡️ Resilient OTP GenServer Caching**: A centralized `WeatherServer` manages the simulation session state, histories, and implements a **15-minute caching mechanism** for Open-Meteo API responses to respect rate limits.
3.  **📈 Ornstein-Uhlenbeck Python Engine**: Python implements a mean-reverting random walk model for temperature and relative humidity. It prevents values from drifting to infinity over longer forecasting spans (e.g. 30-day monthly forecasts).
4.  **🌧️ Logistic Rain Probability**: Rain probability is calculated statistical-meteorologically based on simulated humidity at each step using a logistic curve.
5.  **🖥️ Premium Dark Mode Dashboard**: Hosts a gorgeous, interactive geo-map (Leaflet.js using CartoDB Dark Matter tiles) and scientific weather charts (Chart.js), plotting:
    *   **Average Temperature Line** (Mean Forecast).
    *   **10th and 90th Percentile Fan Area** (Confidence Intervals).
    *   **5 Random Spaghetti Paths** (Individual chaos trajectories of the Monte Carlo simulation).
    *   **Rain Probability Bar Charts**.
6.  **🧪 Fully Unit-Tested**: Includes a robust ExUnit test suite verifying coordinates, compiler macros, and Python shell execution.

---

## 📊 The Mathematical Model

### Temperature and Humidity Random Walks
Rather than using a simple unbounded random walk, the Python engine models weather progression using the **Ornstein-Uhlenbeck (OU) process**, introducing a mean-reverting drift towards the initial weather state:

$$T_t = T_{t-1} + \theta_T (\mu_T - T_{t-1}) + \epsilon_t, \quad \epsilon_t \sim N(0, \sigma_T^2)$$

$$H_t = H_{t-1} + \theta_H (\mu_H - H_{t-1}) + \eta_t, \quad \eta_t \sim N(0, \sigma_H^2)$$

*   $\theta_T, \theta_H$ are the speeds of mean-reversion.
*   $\mu_T, \mu_H$ are the long-term targets (set to the fetched real-time temperatures).
*   $\sigma_T, \sigma_H$ represent the daily weather volatility (standard deviation).
*   $H_t$ is strictly bounded within $[10\%, 100\%]$.

### Precipitation Modeling
Instead of linear thresholds, rain likelihood on day $t$ is modeled using a smooth **logistic function** centered at $75\%$ relative humidity:

$$P(\text{rain}) = \frac{1}{1 + e^{-0.1(H_t - 75)}}$$

---

## 📂 Project Structure

```text
weather_sim/
├── lib/
│   ├── cities.ex           # Coordinates and metadata of all 34 supported cities
│   ├── weather_api.ex      # Open-Meteo HTTP fetch client (built with Req)
│   ├── weather_runner.ex   # External Python script execution supervisor (System.cmd)
│   ├── weather_server.ex   # Central GenServer managing caching and session history
│   ├── simulation_macro.ex # Metaprogramming macro for city-specific function compilation
│   ├── weather_sim.ex      # Primary entry point utilizing the compile-time macro
│   ├── router.ex           # Plug.Router serving dashboard assets and REST JSON APIs
│   └── application.ex      # Application entry booting the OTP supervision tree
│
├── python/
│   └── weather_monte_carlo.py  # Pure Python Monte Carlo simulation engine
│
├── priv/static/
│   └── index.html          # Interactive Leaflet map & Chart.js HTML5 Web UI
│
├── test/
│   └── weather_sim_test.exs # Comprehensive automated test cases (ExUnit)
│
├── mix.exs                 # Dependencies (req, jason, plug_cowboy) and project config
└── README.md               # User guide & developer documentation
```

---

## 🚀 Installation & Local Run

### Prerequisites
*   **Elixir** (v1.15 or newer)
*   **Erlang/OTP** (v26 or newer)
*   **Python** (v3.8 or newer, no external packages required)

### 1. Fetch Dependencies & Compile
Navigate to the project root and download Elixir dependencies:
```bash
cd "Lab12/weather_sim"
mix deps.get
mix compile
```

### 2. Run the Test Suite
Ensure the Python engine and Elixir bindings are functioning correctly by running ExUnit:
```bash
mix test
```

### 3. Start the Interactive Shell & Server
Launch the interactive shell `iex` with the project included. This automatically boots the supervision tree, starting the `WeatherServer` GenServer and Cowboy web server:
```bash
iex -S mix
```

---

## 🖥️ Usage

### Web Dashboard
Open your favorite web browser and navigate to:
👉 **[http://localhost:4000](http://localhost:4000)**

*   Click on any city marker on the map or select it in the dropdown.
*   Configure the forecasting period (**1 day**, **7 days (weekly)**, or **30 days (monthly)**).
*   Choose your simulation scale (**1,000**, **5,000**, or **10,000** iterations).
*   Press **"Стартирай симулацията"** to run!

### Interactive Elixir Shell
While running in `iex`, you can invoke the dynamically generated city functions directly:
```elixir
# Run a default 7-day forecast with 5,000 simulations for Sofia
WeatherSim.sofia()

# Run a custom 30-day forecast with 10,000 simulations for Plovdiv
WeatherSim.plovdiv(days: 30, simulations: 10000)

# Run a custom forecast for neighboring Bucharest (capital of Romania)
WeatherSim.bucharest(days: 7)
```
