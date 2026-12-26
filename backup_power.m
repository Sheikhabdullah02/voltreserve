1;
% Battery backup for a 300 kW load through a 60-minute power cut: how many strings of cells does each type need?

function [soc, history, lost] = power_cut(cell, series, parallel, watts, minutes)
  r = series*cell.ohm/parallel;  soc = 1;  heat = 0;  history = zeros(1, minutes*60);
  for s = 1:minutes*60
    inside = series*(cell.empty + (cell.full - cell.empty)*soc);
    root = inside^2 - 4*r*watts;
    if root < 0 || soc <= 0, soc = 0; lost = NaN; return; end   % cannot give this much power
    amps = (inside - sqrt(root))/(2*r);
    heat = heat + amps^2*r;
    soc = soc - amps/(parallel*cell.ah*3600);  history(s) = soc;
  end
  lost = heat/(heat + watts*minutes*60);
end

minutes = 60;  reserve = 0.20;  watts = 300e3/(0.95*0.99);      % after inverter and cable losses
% Cell values are typical figures I assumed, not one maker's data sheet. Price is per kWh.
cells = struct('name', {'Lithium-ion', 'Lead-acid', 'Nickel-cadmium'}, 'nominal', {3.7, 2.0, 1.2}, ...
  'full', {4.2, 2.15, 1.45}, 'empty', {2.8, 1.75, 1.0}, 'ah', {100, 200, 100}, 'ohm', {0.003, 0.005, 0.008}, ...
  'kg', {1.5, 5.0, 2.5}, 'price', {250, 120, 300});
colours = [0.05 0.45 0.56; 0.85 0.41 0.17; 0.45 0.45 0.45];
f = figure('visible', 'off', 'position', [0 0 760 430]); hold on;
for b = 1:3
  c = cells(b);  series = ceil(700/c.nominal);
  by_energy = ceil(watts*minutes/60/(1 - reserve)/700/c.ah);    % what energy alone suggests
  parallel = by_energy;
  while power_cut(c, series, parallel, watts, minutes) < reserve, parallel = parallel + 1; end
  [soc, history, lost] = power_cut(c, series, parallel, watts, minutes);
  kwh = series*c.nominal*parallel*c.ah/1000;
  fprintf('%-14s strings by energy alone %d, really needed %2d: %4.0f kWh, %4.1f t, %3.0f thousand, %2.0f%% left, %4.1f%% lost as heat\n', ...
    c.name, by_energy, parallel, kwh, series*parallel*c.kg/1000, kwh*c.price/1000, 100*soc, 100*lost);
  assert(soc >= reserve);
  plot((1:numel(history))/60, 100*history, 'color', colours(b,:), 'linewidth', 2);
end
plot([0 minutes], 100*reserve*[1 1], 'k--');
grid on; ylim([0 100]); xlabel('Minutes without mains power'); ylabel('Charge left (%)'); legend({cells.name, '20% reserve'});
print(f, 'backup-power.png', '-dpng', '-r130');
