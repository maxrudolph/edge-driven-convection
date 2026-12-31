function temperature_panel(ax, field)
%TEMPERATURE_PANEL Draw one temperature field at true aspect ratio, in km.
s = journal_style();
imagesc(ax, field.x([1 end]) / 1e3, field.y([1 end]) / 1e3, field.T, ...
    'Interpolation', 'bilinear');
set(ax, 'YDir', 'normal', 'CLim', [100 273], 'Colormap', coolwarm(), ...
    'FontName', s.font, 'FontSize', s.font_size, 'LineWidth', s.axis_line, ...
    'TickDir', 'out', 'Box', 'on', 'Layer', 'top', 'TickLength', [0.008 0]);
axis(ax, 'tight');
end
