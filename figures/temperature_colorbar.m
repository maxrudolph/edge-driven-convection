function temperature_colorbar(fig, position)
%TEMPERATURE_COLORBAR Horizontal color bar; position in mm [x y w h].
s = journal_style();
ax = axes(fig, 'Units', 'centimeters', 'Position', position / 10, ...
    'Visible', 'off', 'CLim', [100 273], 'Colormap', coolwarm());
cb = colorbar(ax, 'southoutside', 'Ticks', [100 150 200 250 273], ...
    'FontSize', s.font_size, 'FontName', s.font, 'LineWidth', s.axis_line);
cb.Units = 'centimeters';
cb.Position = position / 10;
cb.AxisLocation = 'in';           % ticks and label below the bar
cb.Label.String = 'Temperature (K)';
cb.Label.FontSize = s.font_size;
end
