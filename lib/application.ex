defmodule WeatherSim.Application do
  use Application
  require Logger

  @impl true
  def start(_type, _args) do
    # Read port from environment or default to 4000
    port = String.to_integer(System.get_env("PORT") || "4000")

    children = [
      # 1. Start the central WeatherServer GenServer
      {WeatherServer, []},
      
      # 2. Start the HTTP server (Plug.Cowboy) to serve the dashboard and API
      {Plug.Cowboy, scheme: :http, plug: WeatherSim.Router, options: [port: port]}
    ]

    opts = [strategy: :one_for_one, name: WeatherSim.Supervisor]
    
    Logger.info("Starting WeatherSim supervision tree. Dashboard will be available at http://localhost:#{port}")
    
    Supervisor.start_link(children, opts)
  end
end
