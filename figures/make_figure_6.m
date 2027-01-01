function make_figure_6()
%MAKE_FIGURE_6 Heat conducted from one side of the fissure through time.
s = journal_style();
load(fullfile(s.folder, 'data', 'runs.mat'), 'runs');
fig = new_figure(180, 63);
for j = 1:3
    ax = axes(fig, 'Units', 'centimeters', ...
        'Position', [14 + 56*(j-1), 17.5, 50, 39] / 10);
    hold(ax, 'on');
    lines = gobjects(1, numel(s.thickness));
    for i = [5 4 3 1 2]                 % steady curves on top of unsteady ones
        run = find_run(runs, s.thickness(i), s.log10_mu(j));
        % Skip t = 0: that value depends only on the mesh spacing
        lines(i) = plot(ax, run.time_yr(2:end) / 1e6, run.fissure_flux(2:end), s.style{i}, ...
            'Color', s.color(i,:), 'LineWidth', s.width(i), ...
            'DisplayName', sprintf('%g km', s.thickness(i)));
    end
    set(ax, 'YScale', 'log', 'XLim', [0 60], 'YLim', [200 4000], 'YTick', [200 500 1000 2000 4000]);
    if j == 1
        ylabel(ax, 'Heat flow from fissure (W m^{-1})');
    else
        ax.YTickLabel = [];
    end
    xlabel(ax, 'Time (Myr)');
    title(ax, sprintf('\\mu_b = 10^{%d} Pa s', s.log10_mu(j)));
    panel_letter(ax, j);
end
thickness_legend(fig, lines);
save_figure(fig, 'Figure_6');
end
