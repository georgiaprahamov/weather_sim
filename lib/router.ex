defmodule WeatherSim.Router do
  use Plug.Router
  require Logger

  plug Plug.Static,
    at: "/",
    from: :weather_sim,
    only: ["css", "js", "images", "favicon.ico"]

  plug :match
  
  plug Plug.Parsers,
    parsers: [:urlencoded, :json],
    pass: ["*/*"],
    json_decoder: Jason

  plug :dispatch

  get "/" do
    priv_dir = :code.priv_dir(:weather_sim)
    index_path = Path.join([priv_dir, "static", "index.html"])
    
    if File.exists?(index_path) do
      conn
      |> put_resp_content_type("text/html")
      |> send_file(200, index_path)
    else
      conn
      |> put_resp_content_type("text/plain")
      |> send_resp(500, "Dashboard index.html not found in priv/static/")
    end
  end

  get "/api/cities" do
    cities = WeatherSim.Cities.all()
    # Convert cities keyword list to JSON-friendly map list
    cities_json = 
      Enum.map(cities, fn {key, meta} ->
        Map.merge(meta, %{key: to_string(key)})
      end)

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, Jason.encode!(cities_json))
  end

  get "/api/history" do
    history = WeatherServer.get_history()
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, Jason.encode!(history))
  end

  get "/api/simulate" do
    conn = fetch_query_params(conn)
    city = conn.query_params["city"]
    days = String.to_integer(conn.query_params["days"] || "7")
    simulations = String.to_integer(conn.query_params["simulations"] || "5000")

    if city && city != "" do
      Logger.info("API request to simulate city=#{city}, days=#{days}, simulations=#{simulations}")
      case WeatherServer.simulate(city, days, simulations) do
        {:ok, result} ->
          conn
          |> put_resp_content_type("application/json")
          |> send_resp(200, Jason.encode!(%{status: "success", data: result}))
        
        {:error, reason} ->
          Logger.error("Simulation failed in API: #{inspect(reason)}")
          conn
          |> put_resp_content_type("application/json")
          |> send_resp(400, Jason.encode!(%{status: "error", message: to_string(reason)}))
      end
    else
      conn
      |> put_resp_content_type("application/json")
      |> send_resp(400, Jason.encode!(%{status: "error", message: "Missing 'city' parameter"}))
    end
  end

  post "/api/clear" do
    WeatherServer.clear()
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, Jason.encode!(%{status: "success"}))
  end

  match _ do
    conn
    |> put_resp_content_type("text/plain")
    |> send_resp(404, "Page Not Found")
  end
end
