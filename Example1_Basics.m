%% Example 1 - Why repel labels?
% Twenty fictitious wind measurement stations are drawn twice:
%   - left:  with MATLAB's text function, the labels overlap;
%   - right: with repelLabels, every label goes to the nearest free place.
%
% repelLabels is a MATLAB adaptation of the R package ggrepel by Kamil
% Slowikowski (https://ggrepel.slowkow.com).
%
% HOW TO RUN: put this file and repelLabels.m in the same folder, open this
% file in MATLAB and click "Run" (or type Example1_Basics in the Command
% Window). Each section starting with %% can also be run on its own.

%% 1. The data
% Position of each station, in km. Station k is at (x(k), y(k)).
x = [0.95 1.05 1.12 1.15 1.20 1.29 1.34 1.42 ...
     2.45 2.55 2.62 2.65 2.74 2.81 2.85 2.94 ...
     0.70 1.65 2.08 3.20];
y = [0.78 0.88 0.76 0.94 0.83 0.89 0.75 0.84 ...
     1.54 1.65 1.53 1.70 1.62 1.54 1.67 1.59 ...
     1.71 1.46 0.54 0.90];

% Names "W01", "W02", ..., "W20". compose writes each number of 1:20 into
% the pattern "W%02d" (%02d = an integer written with 2 digits).
labels = compose("W%02d", 1:20);

%% 2. A figure with two panels side by side
% gcf means "get current figure": the figure that was just created.
figure
set(gcf, 'Color', 'w', 'Position', [100 100 1000 420])  % white, 1000 x 420 pixels

% tiledlayout prepares a grid of 1 row and 2 columns of panels ("tiles").
% nexttile moves to the next panel; the plotting commands that follow draw
% into it. gca means "get current axes": the panel we are drawing in.
tiledlayout(1, 2, 'TileSpacing', 'compact')

%% 3. Left panel: ordinary text labels
nexttile
scatter(x, y, 30, 'filled')               % 30 = marker area, in points^2
axis equal                                % same scale on x and y (it is a map)
xlim([0.35 3.65])
ylim([0.15 2.15])
grid on
box on
xlabel('Easting (km)')
ylabel('Northing (km)')
title('text: the labels overlap')

% text accepts all the points at once: no loop is needed.
text(x, y, labels, 'VerticalAlignment', 'bottom')

%% 4. Right panel: labels placed by repelLabels
nexttile
scatter(x, y, 30, 'filled')               % same plot as on the left
axis equal
xlim([0.35 3.65])
ylim([0.15 2.15])
grid on
box on
xlabel('Easting (km)')
ylabel('Northing (km)')
title('repelLabels: no overlap')

% IMPORTANT: finish the plot (limits, axis equal, titles...) BEFORE calling
% repelLabels, because the labels are placed for the plot as it looks now.
hText = repelLabels(gca, x, y, labels);

% hText contains one text object per station. isgraphics(hText) is true
% for the labels that were drawn (a label that does not fit is left out).
fprintf('%d of %d labels were placed.\n', nnz(isgraphics(hText)), numel(labels))
