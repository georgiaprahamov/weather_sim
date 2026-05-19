#!/usr/bin/env python3
import argparse
import json
import random
import math

def calculate_percentile(data, percentile):
    """Simple percentile calculator without numpy."""
    size = len(data)
    if size == 0:
        return 0.0
    sorted_data = sorted(data)
    index = (size - 1) * percentile
    lower = math.floor(index)
    upper = math.ceil(index)
    if lower == upper:
        return sorted_data[int(index)]
    return sorted_data[lower] * (upper - index) + sorted_data[upper] * (index - lower)

def simulate_weather(temp, humidity, days, simulations):
    # Model parameters
    # Mean reversion speed
    theta_temp = 0.15
    theta_hum = 0.15
    
    # Volatility (standard deviation)
    sigma_temp = 2.5
    sigma_hum = 6.0
    
    # Keep the initial values as the long-term target (mu)
    mu_temp = temp
    mu_hum = humidity

    # Daily aggregation lists
    # Each list will store 'simulations' values for that day
    daily_temps = [[] for _ in range(days)]
    daily_hums = [[] for _ in range(days)]
    daily_rain_counts = [0] * days

    # Sample trajectories (we save 5 sample paths to render on the frontend)
    sample_paths = []
    num_samples = min(5, simulations)
    
    for sim_idx in range(simulations):
        current_t = temp
        current_h = humidity
        
        path_temps = []
        path_hums = []
        path_rain = []
        
        for d in range(days):
            # Ornstein-Uhlenbeck process: dX_t = theta * (mu - X_t) * dt + sigma * dW_t
            # Temperature step
            dt_noise = random.gauss(0, sigma_temp)
            current_t = current_t + theta_temp * (mu_temp - current_t) + dt_noise
            
            # Humidity step (bounded between 10% and 100%)
            dh_noise = random.gauss(0, sigma_hum)
            current_h = current_h + theta_hum * (mu_hum - current_h) + dh_noise
            current_h = max(10.0, min(100.0, current_h))
            
            # Determine if it rains on this day in this simulation run
            # Logistic probability: P(rain) = 1 / (1 + e^-k*(H - H0))
            # Centers at 75% humidity, k=0.1
            rain_prob = 1.0 / (1.0 + math.exp(-0.1 * (current_h - 75.0)))
            it_rained = random.random() < rain_prob
            
            # Save for aggregation
            daily_temps[d].append(current_t)
            daily_hums[d].append(current_h)
            if it_rained:
                daily_rain_counts[d] += 1
                
            path_temps.append(round(current_t, 2))
            path_hums.append(round(current_h, 2))
            path_rain.append(it_rained)
            
        if sim_idx < num_samples:
            sample_paths.append({
                "run_id": sim_idx + 1,
                "temps": path_temps,
                "hums": path_hums
            })

    # Compile the final statistics for each day
    forecast_days = []
    total_rain_prob = 0.0
    total_avg_temp = 0.0

    for d in range(days):
        temps_on_day = daily_temps[d]
        hums_on_day = daily_hums[d]
        
        avg_t = sum(temps_on_day) / simulations
        avg_h = sum(hums_on_day) / simulations
        
        min_t = calculate_percentile(temps_on_day, 0.10) # 10th percentile
        max_t = calculate_percentile(temps_on_day, 0.90) # 90th percentile
        
        rain_p = daily_rain_counts[d] / simulations
        
        total_rain_prob += rain_p
        total_avg_temp += avg_t
        
        forecast_days.append({
            "day": d + 1,
            "average_temp": round(avg_t, 2),
            "min_temp": round(min_t, 2),
            "max_temp": round(max_t, 2),
            "average_humidity": round(avg_h, 2),
            "rain_probability": round(rain_p * 100, 2) # in %
        })

    # Overall summary averages
    summary = {
        "average_temp": round(total_avg_temp / days, 2),
        "rain_probability": round((total_rain_prob / days) * 100, 2),
        "days": days,
        "simulations": simulations
    }

    output_data = {
        "summary": summary,
        "forecast": forecast_days,
        "sample_paths": sample_paths
    }

    return output_data

def main():
    parser = argparse.ArgumentParser(description="Monte Carlo Weather Simulator")
    parser.add_argument("--temp", type=float, required=True, help="Current temperature in Celsius")
    parser.add_argument("--humidity", type=float, required=True, help="Current relative humidity in percentage")
    parser.add_argument("--days", type=int, default=7, help="Number of forecast days (e.g., 1, 7, 30)")
    parser.add_argument("--simulations", type=int, default=5000, help="Number of Monte Carlo simulations")
    
    args = parser.parse_args()
    
    result = simulate_weather(args.temp, args.humidity, args.days, args.simulations)
    print(json.dumps(result))

if __name__ == "__main__":
    main()
