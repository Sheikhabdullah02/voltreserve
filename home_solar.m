1;
% A home with 6 kW of solar panels and a 13.5 kWh battery, for different loads.

function day = run_home(sun, load, kwh)
  % Repeats the day until the battery ends where it began, so no free energy is counted.
  low = 0.10;  high = 0.95;  one_way = sqrt(0.95);   % 95% there and back
  soc = 0.5;  step = 1/60;
  for pass = 1:20
    start = soc;  log = zeros(size(sun));  grid_in = 0;  grid_out = 0;
    for i = 1:numel(sun)
      spare = sun(i) - load;                        % kW
      if spare >= 0
        into = min(spare*one_way, (high - soc)*kwh/step);
        soc = soc + into*step/kwh;
        grid_out = grid_out + max(0, spare - into/one_way)*step;
      else
        out = min(-spare/one_way, (soc - low)*kwh/step);
        soc = soc - out*step/kwh;
        grid_in = grid_in + (-spare - out*one_way)*step;
      end
      log(i) = soc;
    end
    if abs(soc - start) < 1e-6, break; end
  end
  day = struct('soc', log, 'bought', grid_in, 'sold', grid_out, 'used', load*24);
end

hours = (0:1439)/60;
irradiance = 850*exp(-(hours - 12).^2 / (2*2.5^2)) .* (hours >= 6 & hours <= 18) * 0.9;   % W/m2, light cloud
sun = 6 * irradiance/1000 * 0.97 * 0.96;            % kW after converter and inverter losses
fprintf('Solar energy in the day: %.1f kWh\n', sum(sun)/60);
loads = [0.5 1 2 5 7 9];
for load = loads
  d = run_home(sun, load, 13.5);
  fprintf('%.1f kW all day (%5.1f kWh): %5.1f kWh bought, %4.1f sold, %3.0f%% covered by own solar\n', load, d.used, d.bought, d.sold, 100*(1 - d.bought/d.used));
end
small = run_home(sun, 1, 13.5);  big = run_home(sun, 5, 13.5);
f = figure('visible', 'off', 'position', [0 0 1000 430]);
subplot(1, 2, 1); plot(hours, sun, 'color', [0.85 0.41 0.17], 'linewidth', 2); hold on;
plot([0 24], [5 5], 'k--'); plot([0 24], [1 1], 'color', [0.05 0.45 0.56], 'linewidth', 1.5);
grid on; xlim([0 24]); ylim([0 6]); xlabel('Hour'); ylabel('Power (kW)'); legend('Solar', '5 kW load', '1 kW load');
subplot(1, 2, 2); plot(hours, 100*small.soc, 'color', [0.05 0.45 0.56], 'linewidth', 2); hold on;
plot(hours, 100*big.soc, 'k--', 'linewidth', 1.5);
grid on; xlim([0 24]); ylim([0 100]); xlabel('Hour'); ylabel('Battery charge (%)'); legend('1 kW load', '5 kW load');
print(f, 'home-solar.png', '-dpng', '-r130');
% Self-check: energy bought and made must equal energy used, sold and lost in the battery.
lost = sum(sun)/60 + small.bought - small.used - small.sold;
assert(lost >= 0 && lost < 0.06*13.5);
