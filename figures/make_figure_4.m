function make_figure_4()
%MAKE_FIGURE_4 Final temperature for every thickness and viscosity.
s = journal_style();
data = load(fullfile(s.folder, 'data', 'temperature_fields.mat'));
runs = {'1430_nofissure', '1330_fissure', '1430_fissure', '1530_fissure'};
titles = {'10^{14} Pa s', '10^{13} Pa s', '10^{14} Pa s', '10^{15} Pa s'};

nrow = numel(s.thickness);
W = 180; w = 37; h = w / 5; gap = 5.2; base = 18;         % mm
left = [22 65.5 104 142.5];
H = base + nrow * h + (nrow - 1) * gap + 13;
fig = new_figure(W, H);
page = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1], ...
    'XLim', [0 W], 'YLim', [0 H], 'Visible', 'off');
hold(page, 'on');
center = {'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle'};

for i = 1:nrow
    y = base + (nrow - i) * (h + gap);
    text(page, 11, y + h/2, sprintf('%g km', s.thickness(i)), center{:});
    for j = 1:4
        ax = axes(fig, 'Units', 'centimeters', 'Position', [left(j) y w h] / 10);
        name = sprintf('f_%gkm_%s', s.thickness(i), runs{j});
        temperature_panel(ax, data.(name));
        set(ax, 'XTick', [], 'YTick', []);
        text(page, left(j), y + h + 2, char('a' + 4 * (i - 1) + j - 1), ...
            'FontWeight', 'bold', 'VerticalAlignment', 'middle');
    end
end
top = base + nrow * h + (nrow - 1) * gap;
for j = 1:4
    text(page, left(j) + w/2, top + 4, ['\mu_b = ' titles{j}], center{:});
end
text(page, left(1) + w/2, top + 9, 'Without fissure', center{:}, 'FontWeight', 'bold');
text(page, (left(2) + left(4) + w) / 2, top + 9, 'With fissure', center{:}, 'FontWeight', 'bold');
plot(page, [62.2 62.2], [base H-1.5], 'k--', 'LineWidth', s.axis_line);
text(page, 4, (base + top) / 2, 'Ice shell thickness, {\ith}', center{:}, 'Rotation', 90);
% every panel is 5h wide and h high
text(page, left(1), 11, 'Each panel is 5{\ith} wide', 'VerticalAlignment', 'middle');
temperature_colorbar(fig, [85 11 70 3]);
save_figure(fig, 'Figure_4');
end
