function temperature_colorbar(fig, position)
%TEMPERATURE_COLORBAR Color bar at POSITION in mm [x y w h].
%   Horizontal with labels below, or vertical with labels on the right if it
%   is taller than it is wide.
s = journal_style();
% Keep the invisible axes clear of the bar: labels go on the side away from them
if position(4) > position(3)
    side = 'eastoutside';
    offset = [-15 0 0 0];
else
    side = 'southoutside';
    offset = [0 15 0 0];
end
ax = axes(fig, 'Units', 'centimeters', 'Position', (position + offset) / 10, ...
    'Visible', 'off', 'CLim', [100 273], 'Colormap', coolwarm());
cb = colorbar(ax, side, 'Ticks', [100 150 200 250 273], ...
    'FontSize', s.font_size, 'FontName', s.font, 'LineWidth', s.axis_line);
cb.Units = 'centimeters';
cb.Position = position / 10;
cb.AxisLocation = 'out';
cb.Label.String = 'Temperature (K)';
cb.Label.FontSize = s.font_size;
end
