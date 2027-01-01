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
s.line = 1.5;                   % pt

% One color, line style and marker per ice shell thickness. The 10-40 km
% entries are those of the original submission (MATLAB's default colors);
% 5 km was added in the revision.
s.thickness = [5 10 20 30 40];  % km
s.color = [0 0 0; 0 0.447 0.741; 0.850 0.325 0.098; ...
    0.929 0.694 0.125; 0.494 0.184 0.556];
s.style = {'-', '-', '--', ':', '-.'};
s.width = [1.5 1.5 1.5 1.5 1.5];
s.marker = {'p', 'o', 's', '^', 'd'};

% One color per melting-point viscosity, as in the original submission
s.log10_mu = [13 14 15];
s.mu_color = [0 0.447 0.741; 0.850 0.325 0.098; 0.929 0.694 0.125];

s.folder = fileparts(mfilename('fullpath'));
end
