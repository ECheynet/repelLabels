%% Example 2 - A small gallery of options, after the ggrepel examples
% Six panels show the same cars (the "mtcars" data used by ggrepel) with
% different options of repelLabels. Each panel follows one example of
% https://ggrepel.slowkow.com/articles/examples
%
%   1. Default settings
%   2. Hide some of the labels             ("Hide some of the labels")
%   3. Let labels cover the points         ("Do not repel labels from data points")
%   4. Labels in boxes, coloured by group  (geom_label_repel)
%   5. Keep labels in one area             ("Limit labels to a specific area")
%   6. Always draw leader lines            ("Always (or never) draw line segments")
%
% Files needed in the same folder: repelLabels.m and mtcarsData.m.

%% 1. The data
cars = mtcarsData();     % a table: cars.name, cars.mpg, cars.wt, ...
x = cars.wt;             % weight (1000 lb)
y = cars.mpg;            % fuel economy (miles per gallon)

%% 2. The figure: 2 rows x 3 columns of panels
figure
set(gcf, 'Color', 'w', 'Position', [50 50 1350 800])

% We keep the layout in a variable to give it axis labels shared by all
% panels. Do this BEFORE adding labels: it changes the size of the panels.
layout = tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
xlabel(layout, 'Weight (1000 lb)')
ylabel(layout, 'Fuel economy (miles per gallon)')

%% Panel 1 - Default settings
nexttile
scatter(x, y, 30, 'filled')
xlim([1 6])
ylim([8 36])
title('1. Default')
repelLabels(gca, x, y, cars.name, 'FontSize', 9);

%% Panel 2 - Hide some of the labels
% Only the Mercedes ("Merc ...") are labelled. The other names are replaced
% by "" (empty text): their points get no label, but the labels still keep
% away from them.
labels = cars.name;
labels(~startsWith(cars.name, "Merc")) = "";     % ~ means "not"

nexttile
scatter(x, y, 30, 'filled')
xlim([1 6])
ylim([8 36])
title('2. Hide some labels')
repelLabels(gca, x, y, labels, 'FontSize', 9);

%% Panel 3 - Let labels cover the points
% With 'RepelPoints' set to false, labels only avoid each other.
nexttile
scatter(x, y, 30, 'filled')
xlim([1 6])
ylim([8 36])
title('3. Labels may cover points')
repelLabels(gca, x, y, cars.name, 'FontSize', 9, 'RepelPoints', false);

%% Panel 4 - Labels in boxes, one colour per number of cylinders
% unique returns, as third output, the group number of each car:
% 1 for 4 cylinders, 2 for 6 cylinders, 3 for 8 cylinders.
[~, ~, group] = unique(cars.cyl);
palette = lines(3);                % 3 colours, one per row: [red green blue]
colors = palette(group, :);        % one row (one colour) per car

nexttile
scatter(x, y, 30, colors, 'filled')
xlim([1 6])
ylim([8 36])
title('4. Boxes: 4, 6 and 8 cylinders')
% Boxes take more room: a smaller font and less space inside the boxes
% ('LabelPadding', in pixels) let all the labels fit.
repelLabels(gca, x, y, cars.name, 'FontSize', 8, 'Box', true, ...
    'LabelPadding', 2, 'Color', colors);

%% Panel 5 - Keep the labels to the right of a line
% Only the light cars are labelled, and 'XLim' keeps their labels to the
% right of x = 3. NaN means "no limit" (here: up to the right edge).
% 'MaxDistance', Inf lets the labels travel as far as needed.
labels = cars.name;
labels(cars.wt >= 2.5) = "";

nexttile
scatter(x, y, 30, 'filled')
xline(3, '--')                     % vertical dashed line at x = 3
xlim([1 6])
ylim([8 36])
title('5. Labels only where x > 3')
repelLabels(gca, x, y, labels, 'FontSize', 9, ...
    'XLim', [3 NaN], 'MaxDistance', Inf);

%% Panel 6 - Always draw leader lines
% A leader line is normally drawn only when the label is more than 6
% pixels away from its marker. 'MinSegmentLength', 0 draws all of them
% ('MinSegmentLength', Inf would draw none).
nexttile
scatter(x, y, 30, 'filled')
xlim([1 6])
ylim([8 36])
title('6. Always draw leader lines')
repelLabels(gca, x, y, cars.name, 'FontSize', 9, 'MinSegmentLength', 0);
