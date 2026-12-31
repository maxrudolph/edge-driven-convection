function flux_profiles(name, normalized)
%FLUX_PROFILES Surface heat flux against distance, one panel per viscosity.
%   With NORMALIZED true, flux is divided by the conductive value k*dT/h.
s = journal_style();
load(fullfile(s.folder, 'data', 'runs.mat'), 'runs');
k = 2.3; dT = 173;                      % W/m/K, K
fig = new_figure(180, 63);
for j = 1:3
    ax = axes(fig, 'Units', 'centimeters', ...
        'Position', [14 + 56*(j-1), 17.5, 50, 39] / 10);
    hold(ax, 'on');
    lines = gobjects(1, numel(s.thickness));
    for i = 1:numel(s.thickness)
        run = find_run(runs, s.thickness(i), s.log10_mu(j));
        h = 1e3 * run.h_km;
        flux = run.surface_flux(:);
        if normalized, flux = flux / (k * dT / h); end
        lines(i) = plot(ax, run.surface_x(:) / h, flux, s.style{i}, ...
            'Color', s.color(i,:), 'LineWidth', s.width(i), ...
            'DisplayName', sprintf('%g km', s.thickness(i)));
    end
    xlim(ax, [0 5]);
    if normalized
        ylim(ax, [0 12]);
        yline(ax, 1, 'Color', 0.6*[1 1 1], 'LineWidth', s.axis_line);
        ylab = 'Local Nusselt number';
    else
        ylim(ax, [0 0.7]);
        ylab = 'Surface heat flux (W m^{-2})';
    end
    if j == 1, ylabel(ax, ylab); else, ax.YTickLabel = []; end
    xlabel(ax, 'Distance from fissure, {\itx}/{\ith}');
    title(ax, sprintf('\\mu_b = 10^{%d} Pa s', s.log10_mu(j)));
    panel_letter(ax, j);
end
thickness_legend(fig, lines);
save_figure(fig, name);
end
