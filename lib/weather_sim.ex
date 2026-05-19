defmodule WeatherSim do
  @moduledoc """
  Main module for the weather simulation application.
  Generates helper functions at compile-time for Sofia, Plovdiv, and all other region centers and neighboring capitals
  using the `SimulationMacro` module.
  """
  
  # Inject dynamic functions at compile time for all cities
  use SimulationMacro
end
