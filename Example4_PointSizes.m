%% Example 4 - Points of different sizes, and logarithmic axes
% Left:  a bubble chart. Each bubble has its own size, and each leader
%        line starts at the edge of its bubble. ggrepel example:
%        "Repel labels from data points with different sizes".
% Right: the same cars on logarithmic axes. ggrepel example:
%        "Modified coordinates".
%
% repelLabels reads the size of the markers from the plot by itself
% (option 'PointRadius', 'auto'), so nothing special is needed.
%
% Files needed in the same folder: repelLabels.m and mtcarsData.m.

%% 1. The data
cars = mtcarsData();
bubbleArea = 1.5*cars.hp;     % marker area (points^2) grows with the horsepower

%% 2. The figure
figure
set(gcf, 'Color', 'w', 'Position', [100 100 1150 480])
tiledlayout(1, 2, 'TileSpacing', 'compact')

%% Left panel: bubble chart
nexttile
scatter(cars.wt, cars.mpg, bubbleArea, 'filled', 'MarkerFaceAlpha', 0.5)
xlim([1 6])
ylim([8 36])
xlabel('Weight (1000 lb)')
ylabel('Miles per gallon')
title('Bubble area = horsepower')

% 'MinSegmentLength', 0 draws every leader line, which shows that the
% lines start at the edge of each bubble.
repelLabels(gca, cars.wt, cars.mpg, cars.name, ...
    'FontSize', 9, 'MinSegmentLength', 0);

%% Right panel: logarithmic axes
nexttile
scatter(cars.hp, cars.mpg, 30, 'filled')
set(gca, 'XScale', 'log', 'YScale', 'log')   % logarithmic x and y axes
xlim([40 400])
ylim([9 40])
xlabel('Horsepower')
ylabel('Miles per gallon')
title('Logarithmic axes')

% Set the scales BEFORE calling repelLabels.
repelLabels(gca, cars.hp, cars.mpg, cars.name, 'FontSize', 9);
