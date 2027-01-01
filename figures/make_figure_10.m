function make_figure_10()
%MAKE_FIGURE_10 Two fissures 35 km apart compared with a single fissure.
%   Melting-point viscosity 1e14 Pa s. The sum adds the heat flux in excess of
%   conduction of two single fissures, one on each side.
s = journal_style();
fields = load(fullfile(s.folder, 'data', 'temperature_fields.mat'));
load(fullfile(s.folder, 'data', 'runs.mat'), 'runs');
load(fullfile(s.folder, 'data', 'two_fissures.mat'), 'two');
k = 2.3; dT = 173;                      % W/m/K, K
spacing = 35;                           % km
thickness = [5 10 20];                  % km

fig = new_figure(180, 112);
left = [13 64 115]; w = 45; h = 18;     % mm
bottom = [86 60 12];                    % two fissures, single fissure, heat flux
for j = 1:3
    H = thickness(j);
    names = {'twofissures', 'fissure'};
    labels = {'two fissures', 'single fissure'};
    for row = 1:2
        field = fields.(sprintf('f_%gkm_1430_%s', H, names{row}));
        extent = min(spacing, field.x(end) / 1e3);      % the 5 km model is 25 km wide
        ax = axes(fig, 'Units', 'centimeters', ...
            'Position', [left(j) bottom(row) w*extent/spacing h] / 10);
        temperature_panel(ax, field);
        set(ax, 'XLim', [0 extent], 'XTick', 0:10:30, 'YTick', [0 H/2 H], ...
            'XTickLabel', []);
        if j == 1, ylabel(ax, 'Height (km)'); end
        if row == 1, title(ax, sprintf('{\\ith} = %g km', H)); end
        text(ax, 1, 1.13, labels{row}, 'Units', 'normalized', ...
            'HorizontalAlignment', 'right');
        panel_letter(ax, 3*(row-1) + j);
    end

    ax = axes(fig, 'Units', 'centimeters', 'Position', [left(j) bottom(3) w 38] / 10);
    hold(ax, 'on');
    yline(ax, 1, 'Color', 0.7*[1 1 1], 'LineWidth', s.axis_line);
    one = find_run(runs, H, 14);
    both = find_run(two, H, 14);
    conductive = k * dT / (1e3 * H);
    x = both.surface_x(:) / 1e3;
    x1 = one.surface_x(:) / 1e3;
    Nu1 = one.surface_flux(:) / conductive;
    excess = interp1(x1, Nu1 - 1, x, 'linear', 0);
    excess(x < x1(1)) = Nu1(1) - 1;
    lines = gobjects(1, 3);
    lines(1) = plot(ax, x, both.surface_flux(:) / conductive, '-', ...
        'Color', s.color(2,:), 'LineWidth', s.line, 'DisplayName', 'Two fissures');
    lines(2) = plot(ax, x1, Nu1, '--', 'Color', s.color(3,:), 'LineWidth', s.line, ...
        'DisplayName', 'Single fissure');
    lines(3) = plot(ax, x, 1 + excess + flip(excess), 'k:', 'LineWidth', s.line, ...
        'DisplayName', 'Sum of two singles');
    set(ax, 'XLim', [0 spacing], 'YLim', [0 9], 'XTick', 0:10:30, 'YTick', 0:2:8);
    xlabel(ax, 'Distance (km)');
    if j == 1, ylabel(ax, 'Local Nusselt number'); else, ax.YTickLabel = []; end
    if j == 1
        lgd = legend(ax, lines, 'Location', 'north', 'Box', 'on');
        lgd.ItemTokenSize = [18 8];
    end
    panel_letter(ax, 6 + j);
end
temperature_colorbar(fig, [163.5 bottom(2) 3 bottom(1)+h-bottom(2)]);
save_figure(fig, 'Figure_10');
end
