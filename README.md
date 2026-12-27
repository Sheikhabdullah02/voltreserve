# Voltreserve: battery simulations in MATLAB

Three battery questions answered with small MATLAB models: an electric car, a solar home and backup power.

## Can a home run on its own solar?

![Solar power and battery charge over a day](home-solar.png)

With 6 kW of panels and a 13.5 kWh battery, on a lightly cloudy day:

| Use all day | Needed | From its own solar |
|---|---|---|
| 0.5 kW | 12 kWh | 100% |
| 1 kW | 24 kWh | 90% |
| 2 kW | 48 kWh | 54% |
| 5 kW | 120 kWh | 22% |

The panels make 26 kWh a day. At 5 kW the battery never gets a chance to charge, so a bigger battery would not help. More panels would.

## How big must a backup battery be?

For 300 kW through a one-hour power cut, keeping 20% spare:

| | Battery needed | Weight | Lost as heat |
|---|---|---|---|
| Lithium-ion | 492 kWh | 2.0 t | 5.5% |
| Lead-acid | 840 kWh | 10.5 t | 23.7% |
| Nickel-cadmium | 841 kWh | 17.5 t | 28.6% |

Dividing energy by time suggests about 420 kWh for all three. That is too small: the lead-acid and nickel-cadmium packs could not push out 300 kW even when full.

## What does fast driving do to a car battery?

![Voltage and temperature at four discharge rates](ev-pack.png)

A 65.9 kWh pack gives 64.2 kWh over two hours but 57.8 kWh in 19 minutes. Without cooling it would reach 94 °C, which is why fast cars cool their batteries.

## Run it

Open any of the three `.m` files in MATLAB and press Run, or:

```bash
octave home_solar.m
```

I ran them in GNU Octave.

## Limits

Cell resistance, weight and price are typical values I assumed, not one maker's data. The backup result depends heavily on the resistance, so replace it with your battery's own figure.
