defmodule WeatherApi do
  require Logger

  @open_meteo_url "https://api.open-meteo.com/v1/forecast"

  @doc """
  Fetches the current temperature and relative humidity for a given latitude and longitude.
  """
  def fetch_weather(lat, lon) do
    params = [
      latitude: lat,
      longitude: lon,
      current: "temperature_2m,relative_humidity_2m"
    ]

    Logger.info("Fetching current weather for coordinates: lat=#{lat}, lon=#{lon}...")

    case Req.get(@open_meteo_url, params: params) do
      {:ok, %Req.Response{status: 200, body: body}} ->
        case body["current"] do
          %{"temperature_2m" => temp, "relative_humidity_2m" => humidity} ->
            Logger.info("Successfully fetched weather: #{temp}°C, #{humidity}% humidity")
            {:ok, %{temperature: temp, humidity: humidity}}
          _ ->
            Logger.error("Response body did not contain current temperature or humidity: #{inspect(body)}")
            {:error, "Invalid response payload"}
        end

      {:ok, %Req.Response{status: status, body: body}} ->
        Logger.error("Failed to fetch weather: status #{status}, body: #{inspect(body)}")
        {:error, "HTTP status #{status}"}

      {:error, reason} ->
        Logger.error("Failed to fetch weather due to network error: #{inspect(reason)}")
        {:error, reason}
    end
  end
end
