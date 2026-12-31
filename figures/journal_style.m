function s = journal_style()
%JOURNAL_STYLE Sizes, fonts and colors shared by all figures.
%
% Wiley, "Guidelines for the Preparation of Figures": 80-180 mm wide, vector
% PDF/EPS for line art, under 10 MB, one file per figure named by number.
% AGU, "In-Depth Text and Graphics Requirements" (read 30 Dec 2026): lowercase
% panel letters, no caption or "Figure N" in the graphic, no rainbow or
% red-green color scales, and line styles or symbols as well as color.
% Text is 8 pt (superscripts about 6 pt), from AGU's former graphics page.

s.full_width = 180;             % mm
s.max_height = 230;             % mm
s.font = 'Arial';
s.font_size = 8;                % pt, all text
s.label_size = 10;              % pt, panel letters
s.axis_line = 0.5;              % pt
s.line = 1.25;                  % pt

% One color, line style and marker per ice shell thickness (Okabe-Ito colors)
s.thickness = [5 10 20 30 40];  % km
s.color = [0 0 0; 0 114 178; 213 94 0; 0 158 115; 204 121 167] / 255;
s.style = {'-', '-', '--', ':', '-.'};
s.width = [2.25 1.25 1.25 1.5 1.25];
s.marker = {'p', 'o', 's', '^', 'd'};

% One color per melting-point viscosity
s.log10_mu = [13 14 15];
s.mu_color = [0 114 178; 213 94 0; 240 228 66] / 255;

s.folder = fileparts(mfilename('fullpath'));
end
