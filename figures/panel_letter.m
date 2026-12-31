function panel_letter(ax, index, dx, dy)
%PANEL_LETTER Bold lowercase letter, offset (mm) from the top left corner.
arguments
    ax
    index (1,1) double
    dx (1,1) double = 0
    dy (1,1) double = 2.4
end
s = journal_style();
drawnow;
units = ax.Units;
ax.Units = 'centimeters';
height = ax.Position(4);
ax.Units = units;
text(ax, dx / 10, height + dy / 10, char('a' + index - 1), ...
    'Units', 'centimeters', 'FontSize', s.label_size, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
end
