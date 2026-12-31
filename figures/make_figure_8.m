function make_figure_8()
%MAKE_FIGURE_8 Heat transport and velocity scalings of the idealized models.
s = journal_style();
data = load(fullfile(s.folder, 'data', 'ideal_scaling.mat'));
cases = {data.contrast0, data.contrast4};
titles = {'Constant viscosity', 'Viscosity contrast 10^4'};
fit_from = [3e3 9e4];                   % convection-dominated range of Ra
names = {'Edge and bottom', 'Edge only', 'Bottom only'};
color = s.color([2 3 1], :);
marker = {'o', 's', '^'};
style = {'-', '--', ':'};
limits = {[10 1e6], [1e2 1e7]};
ylimits = {[0.8 1e2], [1e-3 3e3]};
labels = {'Dimensionless heat flux', 'Dimensionless velocity'};

fig = new_figure(180, 138);
for column = 1:2
    for row = 1:2
        ax = axes(fig, 'Units', 'centimeters', 'Position', ...
            [15 + 86*(column-1), 77 - 65*(row-1), 76, 54] / 10);
        hold(ax, 'on');
        lines = gobjects(1, 3);
        for i = 1:3
            series = cases{column}{3*(row-1) + i};
            Ra = series.Ra(:); value = series.value(:);
            use = Ra > fit_from(column);
            [a, b, db] = fit_power_law(Ra(use), value(use));
            plot(ax, Ra(use), a * Ra(use).^b, style{i}, 'Color', color(i,:), ...
                'LineWidth', s.line);
            plot(ax, Ra, value, marker{i}, 'MarkerSize', 4.5, ...
                'MarkerFaceColor', color(i,:), 'MarkerEdgeColor', 'w', 'LineWidth', 0.3);
            lines(i) = plot(ax, nan, nan, [style{i} marker{i}], 'Color', color(i,:), ...
                'MarkerFaceColor', color(i,:), 'MarkerSize', 4.5, 'LineWidth', s.line, ...
                'DisplayName', sprintf('%s: Ra^{%.3f \\pm %.3f}', names{i}, b, db));
            fprintf('  %s, %s, %s: %.3f +/- %.3f\n', titles{column}, ...
                series.quantity, names{i}, b, db);
        end
        set(ax, 'XScale', 'log', 'YScale', 'log', 'XLim', limits{column}, ...
            'YLim', ylimits{row}, 'XTick', 10.^(1:7), 'XMinorTick', 'off', 'YTick', 10.^(-3:3));
        if row == 2, xlabel(ax, 'Rayleigh number, Ra'); end
        if column == 1, ylabel(ax, labels{row}); end
        if row == 1, title(ax, titles{column}); end
        spots = {'northwest', 'southeast'};
        lgd = legend(ax, lines, 'Location', spots{row}, 'Box', 'off');
        lgd.ItemTokenSize = [20 8];
        panel_letter(ax, row + 2*(column-1));
    end
end
save_figure(fig, 'Figure_8');
end
