function make_figure_2()
%MAKE_FIGURE_2 Model geometry, boundary conditions and initial temperature.
s = journal_style();
Ts = 100; Tb = 273; fill = 0.9;     % K, K, water level / ice thickness
W = 180; H = 64;                    % mm
fig = new_figure(W, H);

% Domain, 5h x h, with axes scaled by h
h = 23; x0 = 40; y0 = 25;           % mm on the page
ax = axes(fig, 'Units', 'centimeters', 'Position', [x0 y0 5*h h] / 10);
y = linspace(0, 1, 256)';
imagesc(ax, [0 5], [0 1], repmat(Tb + (Ts - Tb) * y, 1, 2));
set(ax, 'YDir', 'normal', 'CLim', [Ts Tb], 'Colormap', coolwarm(), ...
    'XLim', [0 5], 'YLim', [0 1], 'XTick', 0:5, 'YTick', []);
xlabel(ax, 'Distance from fissure, {\itx}/{\ith}');

% Fissure wall temperature, drawn as a strip just left of the domain
wall = min(Tb, Ts + (Tb - Ts) * (1 - y) / (1 - fill));
strip = axes(fig, 'Units', 'centimeters', 'Position', [x0-6 y0 4 h] / 10);
imagesc(strip, [0 1], [0 1], repmat(wall, 1, 2));
set(strip, 'YDir', 'normal', 'CLim', [Ts Tb], 'Colormap', coolwarm(), ...
    'XTick', [], 'YLim', [0 1], 'YTick', [0 0.5 0.9 1]);
ylabel(strip, 'Height, {\ity}/{\ith}');

% Annotations, in mm
page = axes(fig, 'Units', 'normalized', 'Position', [0 0 1 1], ...
    'XLim', [0 W], 'YLim', [0 H], 'Visible', 'off');
hold(page, 'on');
label = @(x, y, str, varargin) text(page, x, y, str, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
    'FontSize', s.font_size, varargin{:});
top = y0 + h; right = x0 + 5*h; middle = x0 + 2.5*h;
label(middle + 15, top + 4, '{\itT} = {\itT_s} = 100 K, free slip');
label(middle, y0 + 3.5, '{\itT} = {\itT_b} = 273 K, free slip', 'Color', 'w');
label(right + 4, y0 + h/2, 'Insulating, free slip', 'Rotation', 90);
label(x0 - 4, top + 12, {'Left side, with fissure:', ...
    'wall temperature (strip), free slip'});
plot(page, [x0-4 x0-4], [top+7.5 top+1], 'k', 'LineWidth', s.axis_line);
label(x0 + 47, top + 12, {'Left side, without fissure:', ...
    'insulating, free slip'});
plot(page, [x0+27 x0+0.4], [top+11 top+0.3], 'k', 'LineWidth', s.axis_line);

% Water level and dimensions
yw = y0 + fill * h;
plot(page, [x0-6 x0+14], [yw yw], 'k--', 'LineWidth', s.axis_line);
label(x0 + 15, yw - 0.2, 'water level, 0.9{\ith}', ...
    'HorizontalAlignment', 'left');
double_arrow(page, [x0+3.8*h y0+0.4], [x0+3.8*h top-0.4]);
label(x0 + 3.8*h + 2.5, y0 + 0.55*h, '{\ith}', 'FontAngle', 'normal');
double_arrow(page, [x0+0.4 y0+0.33*h], [right-0.4 y0+0.33*h]);
label(x0 + 1.9*h, y0 + 0.33*h + 2.6, '{\itL} = 5{\ith}');

temperature_colorbar(fig, [x0+27 10 60 3]);
save_figure(fig, 'Figure_2');
end

function double_arrow(ax, from, to)
% Straight line with a filled head at each end; coordinates in mm.
plot(ax, [from(1) to(1)], [from(2) to(2)], 'k', 'LineWidth', 0.75);
u = (to - from) / norm(to - from);
n = [-u(2) u(1)];
for tip = {from, u; to, -u}'
    p = [tip{1}; tip{1} + 2*tip{2} + 0.7*n; tip{1} + 2*tip{2} - 0.7*n];
    patch(ax, p(:,1), p(:,2), 'k', 'EdgeColor', 'none');
end
end
