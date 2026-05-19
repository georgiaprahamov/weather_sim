defmodule WeatherRunner do
  require Logger

  @doc """
  Executes the external Python script to perform the Monte Carlo weather simulation.
  Returns `{:ok, decoded_results}` or `{:error, reason}`.
  """
  def run_simulation(temp, humidity, days, simulations \\ 5000) do
    # Find the python directory path or just locate the file inside the project
    project_root = File.cwd!()
    python_script = Path.join([project_root, "python", "weather_monte_carlo.py"])
    
    # We will pass arguments: temperature, humidity, days, simulations
    args = [
      python_script,
      "--temp", to_string(temp),
      "--humidity", to_string(humidity),
      "--days", to_string(days),
      "--simulations", to_string(simulations)
    ]
    
    Logger.info("Executing Python Monte Carlo simulation with: temp=#{temp}°C, humidity=#{humidity}%, days=#{days}, simulations=#{simulations}...")
    
    case System.cmd("python3", args) do
      {output, 0} ->
        case Jason.decode(output) do
          {:ok, data} -> 
            Logger.info("Simulation successfully completed and decoded.")
            {:ok, data}
          {:error, err} -> 
            Logger.error("Failed to decode Python simulation output: #{inspect(err)}. Output: #{output}")
            {:error, "Invalid JSON from simulation"}
        end
      {error_output, exit_code} ->
        Logger.error("Python script exited with code #{exit_code}: #{error_output}")
        {:error, "Simulation process failed with code #{exit_code}"}
    end
  end
end
