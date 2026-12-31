function thickness_legend(fig, lines)
%THICKNESS_LEGEND One shared legend, centered along the bottom of the figure.
s = journal_style();
lgd = legend(lines(1).Parent, lines, 'Orientation', 'horizontal', ...
    'Box', 'off', 'FontSize', s.font_size, 'AutoUpdate', 'off');
lgd.ItemTokenSize = [24 8];
lgd.Title.String = '';
position = arrayfun(@(l) l.Parent, lines(1)).Position;
lgd.Units = 'centimeters';
drawnow;
lgd.Position(1) = (fig.Position(3) - lgd.Position(3)) / 2;
lgd.Position(2) = 0.25;
lines(1).Parent.Position = position;
end
