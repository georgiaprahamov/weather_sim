defmodule SimulationMacro do
  @doc """
  Generates functions dynamically at compile time for each city in the Cities config.
  Each generated function will call the central WeatherServer GenServer to perform the simulation.
  """
  defmacro __using__(_opts \\ []) do
    cities = WeatherSim.Cities.all()

    quote do
      # For each city, generate a public function.
      # Example: WeatherSim.sofia(opts \\ [])
      # Supported options: :days (1, 7, 30), :simulations (integer)
      unquote(
        Enum.map(cities, fn {city_atom, _info} ->
          quote do
            @doc """
            Performs Monte Carlo weather simulation for #{unquote(Atom.to_string(city_atom) |> String.capitalize())}.
            Options:
              * `:days` - Number of days to simulate (default 7).
              * `:simulations` - Number of random walks (default 5000).
            """
            def unquote(city_atom)(opts \\ []) do
              days = Keyword.get(opts, :days, 7)
              simulations = Keyword.get(opts, :simulations, 5000)
              
              WeatherServer.simulate(unquote(to_string(city_atom)), days, simulations)
            end
          end
        end)
      )

      @doc """
      Returns a list of all configured city atoms.
      """
      def list_cities do
        unquote(Enum.map(cities, fn {k, _v} -> k end))
      end

      @doc """
      Returns the metadata of all supported cities.
      """
      def cities_meta do
        unquote(Macro.escape(cities))
      end
      
      @doc """
      Runs simulations for all configured cities in parallel.
      """
      def simulate_all(opts \\ []) do
        list_cities()
        # Run in parallel using Task.async_stream to speed up
        |> Task.async_stream(fn city ->
          {city, apply(__MODULE__, city, [opts])}
        end, timeout: 60_000)
        |> Enum.map(fn {:ok, res} -> res end)
        |> Map.new()
      end
    end
  end
end
