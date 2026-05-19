
defmodule WeatherServer do
  use GenServer
  require Logger

  # Client API

  @doc """
  Starts the WeatherServer GenServer.
  """
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, :ok, Keyword.put_new(opts, :name, __MODULE__))
  end

  @doc """
  Triggers a weather simulation for a city.
  Calls the GenServer process.
  """
  def simulate(city, days \\ 7, simulations \\ 5000) do
    # Convert city to string if it's an atom
    city_str = if is_atom(city), do: Atom.to_string(city), else: city

    # 60s timeout as Monte Carlo simulations with large iterations may take a few seconds
    GenServer.call(__MODULE__, {:simulate, city_str, days, simulations}, 60_000)
  end

  @doc """
  Gets the list of past simulations run during this server session.
  """
  def get_history do
    GenServer.call(__MODULE__, :get_history)
  end

  @doc """
  Clears the cache and simulation history.
  """
  def clear do
    GenServer.cast(__MODULE__, :clear)
  end

  # Server Callbacks

  @impl true
  def init(:ok) do
    Logger.info("WeatherServer GenServer successfully started.")
    {:ok, %{history: [], cache: %{}}}
  end

  @impl true
  def handle_call({:simulate, city_str, days, simulations}, _from, state) do
    case WeatherSim.Cities.find(city_str) do
      nil ->
        Logger.warning("City not found in configuration: #{city_str}")
        {:reply, {:error, "City #{city_str} not found in configuration"}, state}

      city_meta ->
        # 1. Fetch temperature and humidity (check cache first)
        case get_weather_data(city_str, city_meta, state.cache) do
          {:ok, weather, new_cache} ->
            # 2. Run Python Monte Carlo simulation
            case WeatherRunner.run_simulation(weather.temperature, weather.humidity, days, simulations) do
              {:ok, sim_result} ->
                # Build history entry
                history_entry = %{
                  id: System.unique_integer([:positive, :monotonic]),
                  city: city_str,
                  name: city_meta.name,
                  lat: city_meta.lat,
                  lon: city_meta.lon,
                  type: city_meta.type,
                  days: days,
                  simulations: simulations,
                  initial_temp: weather.temperature,
                  initial_humidity: weather.humidity,
                  timestamp: DateTime.utc_now() |> DateTime.to_iso8601(),
                  summary: sim_result["summary"],
                  forecast: sim_result["forecast"],
                  sample_paths: sim_result["sample_paths"]
                }

                # Prepend to history, keeping up to 100 records
                new_history = Enum.take([history_entry | state.history], 100)
                new_state = %{state | cache: new_cache, history: new_history}

                {:reply, {:ok, history_entry}, new_state}

              {:error, reason} ->
                {:reply, {:error, reason}, state}
            end

          {:error, reason} ->
            {:reply, {:error, reason}, state}
        end
    end
  end

  @impl true
  def handle_call(:get_history, _from, state) do
    {:reply, state.history, state}
  end

  @impl true
  def handle_cast(:clear, _state) do
    Logger.info("WeatherServer cache and history cleared.")
    {:noreply, %{history: [], cache: %{}}}
  end

  # Cache & API Helpers

  defp get_weather_data(city_str, city_meta, cache) do
    now = DateTime.utc_now()
    # Cache duration: 15 minutes = 900 seconds
    case Map.get(cache, city_str) do
      %{temperature: temp, humidity: hum, fetched_at: fetched_at} ->
        diff = DateTime.diff(now, fetched_at, :second)
        if diff < 900 do
          Logger.info("Using cached weather data for #{city_str} (fetched #{diff}s ago)")
          {:ok, %{temperature: temp, humidity: hum}, cache}
        else
          fetch_and_cache(city_str, city_meta, cache, now)
        end

      _ ->
        fetch_and_cache(city_str, city_meta, cache, now)
    end
  end

  defp fetch_and_cache(city_str, city_meta, cache, now) do
    case WeatherApi.fetch_weather(city_meta.lat, city_meta.lon) do
      {:ok, %{temperature: temp, humidity: hum}} ->
        new_cache_entry = %{temperature: temp, humidity: hum, fetched_at: now}
        new_cache = Map.put(cache, city_str, new_cache_entry)
        {:ok, %{temperature: temp, humidity: hum}, new_cache}

      {:error, reason} ->
        {:error, reason}
    end
  end
end
