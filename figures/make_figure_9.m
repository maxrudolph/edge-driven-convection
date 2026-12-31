function make_figure_9()
%MAKE_FIGURE_9 Velocity and heat transport of the fissure models against Ra.
s = journal_style();
load(fullfile(s.folder, 'data', 'runs.mat'), 'runs');
rho = 917; g = 0.113; alpha = 3e-4; dT = 173; k = 2.3; cp = 2108;
kappa = k / (rho * cp);                 % m^2/s
year = 365.25 * 24 * 3600;              % s
fit_from = 4e5;                         % additional convection cells above this

r = [runs{:}];
r = [r.h_km; r.log10_mu; r.vmax_mean; r.top_flux_mean];
h = 1e3 * r(1,:); mu = 10.^r(2,:);
Ra = rho * g * alpha * dT * h.^3 ./ (kappa * mu);
velocity = r(3,:) / year .* h / kappa;  % v*h/kappa
flux = r(4,:) / (5 * k * dT);           % total surface heat flow / conductive

fig = new_figure(180, 78);
values = {velocity, flux};
labels = {'Dimensionless velocity, {\itvh}/\kappa', ...
    'Dimensionless heat flux, {\itQ}/(5{\itk}\Delta{\itT})'};
symbols = {'v', 'q'};
for j = 1:2
    ax = axes(fig, 'Units', 'centimeters', ...
        'Position', [15 + 86*(j-1), 19, 76, 53] / 10);
    hold(ax, 'on');
    use = Ra > fit_from;
    [a, b, db] = fit_power_law(Ra(use), values{j}(use));
    x = [min(Ra(use)) max(Ra(use))];
    plot(ax, x, a * x.^b, 'k--', 'LineWidth', s.line);
    fprintf('  %s: exponent %.3f +/- %.3f from %d models\n', symbols{j}, b, db, nnz(use));
    for i = 1:numel(Ra)
        t = s.thickness == h(i) / 1e3; m = s.log10_mu == r(2,i);
        plot(ax, Ra(i), values{j}(i), s.marker{t}, 'MarkerSize', 6, ...
            'MarkerFaceColor', s.mu_color(m,:), 'MarkerEdgeColor', 'k', ...
            'LineWidth', s.axis_line);
    end
    set(ax, 'XScale', 'log', 'YScale', 'log', 'XLim', [3e2 1e8], ...
        'XTick', 10.^(3:8), 'XMinorTick', 'off');
    xlabel(ax, 'Rayleigh number, Ra');
    ylabel(ax, labels{j});
    text(ax, 0.05, 0.90, sprintf('{\\it%s} \\propto Ra^{%.3f \\pm %.3f}', ...
        symbols{j}, b, db), 'Units', 'normalized');
    panel_letter(ax, j);
    if j == 2, set(ax, 'YLim', [1 6], 'YTick', 1:6); end
end

% Legend: marker shape for thickness, fill for viscosity
entries = gobjects(1, 8);
for i = 1:5
    entries(i) = plot(ax, nan, nan, s.marker{i}, 'MarkerSize', 6, ...
        'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', ...
        'DisplayName', sprintf('%g km', s.thickness(i)));
end
for m = 1:3
    entries(5+m) = plot(ax, nan, nan, 'o', 'MarkerSize', 6, ...
        'MarkerFaceColor', s.mu_color(m,:), 'MarkerEdgeColor', 'k', ...
        'DisplayName', sprintf('10^{%d} Pa s', s.log10_mu(m)));
end
thickness_legend(fig, entries);
save_figure(fig, 'Figure_9');
end
