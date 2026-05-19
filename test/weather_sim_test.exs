defmodule WeatherSimTest do
  use ExUnit.Case
  require Logger

  setup_all do
    # Start the WeatherServer if it's not already started in the environment
    case WeatherServer.start_link() do
      {:ok, pid} -> {:ok, server: pid}
      {:error, {:already_started, pid}} -> {:ok, server: pid}
      other -> other
    end
  end

  describe "Cities Metadata" do
    test "returns a non-empty list of cities" do
      cities = WeatherSim.Cities.all()
      assert is_list(cities)
      assert length(cities) > 0
      assert Keyword.has_key?(cities, :sofia)
      assert Keyword.has_key?(cities, :plovdiv)
    end

    test "correctly finds a city by atom key" do
      meta = WeatherSim.Cities.find(:sofia)
      assert is_map(meta)
      assert meta.name == "София"
      assert meta.lat == 42.6977
      assert meta.lon == 23.3219
    end

    test "correctly finds a city by string key" do
      meta = WeatherSim.Cities.find("plovdiv")
      assert is_map(meta)
      assert meta.name == "Пловдив"
      assert meta.type == :bulgaria
    end
  end

  describe "WeatherRunner" do
    test "successfully executes Python Monte Carlo simulation" do
      # Run a fast 1-day simulation with 50 runs
      assert {:ok, result} = WeatherRunner.run_simulation(20.0, 50.0, 1, 50)
      
      assert Map.has_key?(result, "summary")
      assert Map.has_key?(result, "forecast")
      assert Map.has_key?(result, "sample_paths")

      summary = result["summary"]
      assert summary["days"] == 1
      assert summary["simulations"] == 50
      assert is_float(summary["average_temp"])
      assert is_float(summary["rain_probability"])

      forecast = result["forecast"]
      assert length(forecast) == 1
      [day_1] = forecast
      assert day_1["day"] == 1
      assert is_float(day_1["average_temp"])
      assert is_float(day_1["min_temp"])
      assert is_float(day_1["max_temp"])
      assert is_float(day_1["rain_probability"])

      sample_paths = result["sample_paths"]
      assert length(sample_paths) > 0
      [first_sample | _] = sample_paths
      assert is_integer(first_sample["run_id"])
      assert is_list(first_sample["temps"])
      assert is_list(first_sample["hums"])
    end
  end

  describe "WeatherSim Macro Functions" do
    test "WeatherSim exposes dynamically generated functions for cities" do
      # Verify function exports
      exports = WeatherSim.__info__(:functions)
      assert Keyword.has_key?(exports, :sofia)
      assert Keyword.has_key?(exports, :plovdiv)
      assert Keyword.has_key?(exports, :bucharest)
    end

    test "calling WeatherSim.sofia/1 triggers simulation successfully" do
      # Fetch weather from API, simulate in Python
      assert {:ok, result} = WeatherSim.sofia(days: 3, simulations: 100)
      
      assert result.city == "sofia"
      assert result.name == "София"
      assert result.days == 3
      assert result.simulations == 100
      assert length(result.forecast) == 3
      assert is_float(result.initial_temp)
      assert is_integer(result.initial_humidity)
    end
  end
end
