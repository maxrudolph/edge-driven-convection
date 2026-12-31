function save_figure(fig, name)
%SAVE_FIGURE Write output/NAME.pdf (vector, for submission) and a PNG preview.
s = journal_style();
file = fullfile(s.folder, 'output', name);
set(findall(fig, '-property', 'FontName'), 'FontName', s.font);
print(fig, [file '.pdf'], '-dpdf', '-vector');
print(fig, [file '.png'], '-dpng', '-r300');
info = dir([file '.pdf']);
assert(info.bytes < 10e6, '%s.pdf is larger than the 10 MB limit.', name);
size_mm = fig.PaperSize / 72 * 25.4;
fprintf('%s: %.1f x %.1f mm, %.0f kB\n', name, size_mm, info.bytes / 1e3);
close(fig);
end
