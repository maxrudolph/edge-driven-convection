function make_figure_5()
%MAKE_FIGURE_5 Surface heat flux relative to conduction (local Nusselt number).
%   Color shows viscosity and line style shows thickness, as in the original
%   submission. The 5 km curves are thin with small open circles.
s = journal_style();
load(fullfile(s.folder, 'data', 'runs.mat'), 'runs');
k = 2.3; dT = 173;                      % W/m/K, K
fig = new_figure(120, 90);
ax = axes(fig, 'Units', 'centimeters', 'Position', [1.3 1.2 10.4 7.5]);
hold(ax, 'on');
yline(ax, 1, 'Color', 0.7*[1 1 1], 'LineWidth', s.axis_line);
for i = numel(s.thickness):-1:1
    for j = 1:3
        run = find_run(runs, s.thickness(i), s.log10_mu(j));
        h = 1e3 * run.h_km;
        p = plot(ax, run.surface_x(:) / h, run.surface_flux(:) / (k * dT / h), ...
            s.style{i}, 'Color', s.mu_color(j,:), 'LineWidth', s.line);
        if s.thickness(i) == 5
            first = 4 + 4 * j;          % stagger the circles of the three curves
            set(p, 'LineWidth', 0.75, 'Marker', 'o', 'MarkerSize', 3.5, ...
                'MarkerFaceColor', 'w', 'MarkerIndices', first:14:numel(p.XData));
        end
    end
end
set(ax, 'XLim', [0 5], 'YLim', [0 12]);
xlabel(ax, 'Distance from fissure, {\itx}/{\ith}');
ylabel(ax, 'Local Nusselt number');

entries = gobjects(1, 10);               % two columns: viscosity, thickness
for j = 1:3
    entries(j) = plot(ax, nan, nan, '-', 'Color', s.mu_color(j,:), 'LineWidth', s.line, ...
        'DisplayName', sprintf('\\mu_b = 10^{%d} Pa s', s.log10_mu(j)));
end
for i = 4:5                             % blanks below the viscosities
    entries(i) = plot(ax, nan, nan, 'LineStyle', 'none', 'DisplayName', ' ');
end
for i = 1:numel(s.thickness)
    entries(5+i) = plot(ax, nan, nan, s.style{i}, 'Color', 'k', 'LineWidth', s.line, ...
        'DisplayName', sprintf('%g km', s.thickness(i)));
end
set(entries(6), 'LineWidth', 0.75, 'Marker', 'o', 'MarkerSize', 3.5, 'MarkerFaceColor', 'w');
lgd = legend(ax, entries, 'Location', 'northeast', 'NumColumns', 2);
lgd.ItemTokenSize = [26 8];
save_figure(fig, 'Figure_5');
end
