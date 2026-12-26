% An electric car battery pack: voltage and temperature at different discharge rates.
series = 108;  parallel = 3;                 % 324 cells
cell_ah = 55;  cell_v = 3.7;  cell_r = 0.002;  cell_kg = 0.85;  heat_capacity = 1000;
cooling = 6 * 2*(1.8*1.2 + 1.8*0.15 + 1.2*0.15);   % still air over the case (W/K)
soc_points = [0 .05 .1 .2 .3 .4 .5 .6 .7 .8 .9 .95 1];
cell_ocv = [2.80 3.20 3.40 3.52 3.58 3.62 3.65 3.70 3.78 3.90 4.02 4.12 4.20];
ah = parallel*cell_ah;  r = series/parallel*cell_r;  kg = series*parallel*cell_kg;
fprintf('Pack: %.1f V, %.0f Ah, %.1f kWh, %.0f kg of cells\n', series*cell_v, ah, series*cell_v*ah/1000, kg);

rates = [0.5 1 2 3];  shades = [0.60 0.78 0.85; 0.20 0.60 0.70; 0.05 0.45 0.56; 0.85 0.41 0.17];
f = figure('visible', 'off', 'position', [0 0 1000 430]);
for k = 1:numel(rates)
  amps = rates(k)*ah;  soc = 1;  temp = 25;  volts = [];  temps = [];  used = 0;
  while soc > 0
    v = series*interp1(soc_points, cell_ocv, soc, 'pchip') - amps*r;
    if v < series*2.8, break; end
    volts(end+1) = v;  temps(end+1) = temp;
    temp = temp + (amps^2*r - cooling*(temp - 25)) / (kg*heat_capacity);
    soc = soc - amps/(ah*3600);  used = used + v*amps/3.6e6;
  end
  minutes = (0:numel(volts)-1)/60;
  fprintf('%.1fC (%3.0f A): %5.1f min, %4.1f kWh delivered, %4.1f%% charge left, ends at %.1f C\n', rates(k), amps, minutes(end), used, 100*max(soc, 0), temp);
  subplot(1, 2, 1); hold on; plot(minutes, volts, 'color', shades(k,:), 'linewidth', 2);
  subplot(1, 2, 2); hold on; plot(minutes, temps, 'color', shades(k,:), 'linewidth', 2);
end
subplot(1, 2, 1); grid on; xlabel('Minutes'); ylabel('Pack voltage (V)');
legend(arrayfun(@(x) sprintf('%.1fC', x), rates, 'UniformOutput', false));
subplot(1, 2, 2); grid on; xlabel('Minutes'); ylabel('Temperature (C)');
print(f, 'ev-pack.png', '-dpng', '-r130');
