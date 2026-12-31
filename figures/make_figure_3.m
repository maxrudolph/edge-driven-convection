function make_figure_3()
%MAKE_FIGURE_3 Temperature through time for h = 20 km, mu_b = 1e14 Pa s.
s = journal_style();
data = load(fullfile(s.folder, 'data', 'temperature_fields.mat'));
names = sort(fieldnames(data));
names = names(startsWith(names, 'f_time_'));

fig = new_figure(180, 88);
w = 78; h = w / 5; left = [12 98]; bottom = [67 46.5 26];     % mm
for i = 1:numel(names)
    column = 1 + (i > 3);
    row = i - 3 * (column - 1);
    field = data.(names{i});
    ax = axes(fig, 'Units', 'centimeters', ...
        'Position', [left(column) bottom(row) w h] / 10);
    temperature_panel(ax, field);
    set(ax, 'XTick', 0:20:100, 'YTick', 0:10:20);
    if row < 3, ax.XTickLabel = []; else, xlabel(ax, 'Distance from fissure (km)'); end
    if column == 2, ax.YTickLabel = []; else, ylabel(ax, 'Height (km)'); end
    text(ax, 1, 1.13, time_label(field.time_yr), 'Units', 'normalized', ...
        'HorizontalAlignment', 'right');
    panel_letter(ax, i);
end
temperature_colorbar(fig, [60 10 60 3]);
save_figure(fig, 'Figure_3');
end

function str = time_label(years)
if years == 0
    str = 'initial condition';
else
    str = sprintf('%.2g Myr', years / 1e6);
end
end
