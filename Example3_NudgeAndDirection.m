%% Example 3 - Nudge labels and move them in one direction only
% Two classic uses of ggrepel (https://ggrepel.slowkow.com/articles/examples):
%   left:  label the end of each line, beside the plot
%          ("Expand the scale to make room for labels")
%   right: line up labels along the top of the plot
%          ("Align labels on the top or bottom edge")
%
% Two options do the work:
%   'NudgeX' / 'NudgeY'  shift the starting position of the labels (data units)
%   'Direction'          'y' = labels move only up/down, 'x' = only left/right
%
% Files needed in the same folder: repelLabels.m.

%% 1. Data for the left panel: five fictitious towns
% Each column of "population" is one town, each row one year.
year = (2000:2020)';                         % ' turns the row into a column
startValue = [100 95 88 97 92];              % population index in 2000
growthRate = [0.020 0.025 0.030 0.022 0.028];% growth per year
population = startValue .* (1 + growthRate).^(year - 2000);   % 21 x 5 matrix
towns = ["Northtown" "Southville" "Eastport" "Westbury" "Midfield"];

%% 2. Data for the right panel: river level with a few events
day = (1:365)';
level = 2 + 0.8*sin(2*pi*(day - 60)/365) + 0.25*sin(2*pi*day/29);   % metres
eventDay = [95 130 210 282 296 318];
eventName = ["Snowmelt" "Storm Ada" "Dry spell" "Storm Ben" "Storm Cyd" "Flood"];
eventLevel = level(eventDay);                % level on each event day

%% 3. The figure
figure
set(gcf, 'Color', 'w', 'Position', [100 100 1100 430])
tiledlayout(1, 2, 'TileSpacing', 'compact')

%% Left panel: label the end of each line
nexttile
plot(year, population, 'LineWidth', 1.5)     % one line per column
xlim([2000 2025])                            % leave room on the right
xlabel('Year')
ylabel('Population index')
title('Labels at the end of the lines')

% The labels start 0.5 year to the right of the last point ('NudgeX'),
% with their left side there ('HorizontalAlignment','left'), and may only
% move up or down ('Direction','y'), so they keep the order of the lines.
% lines(5) gives the 5 default line colours, so each label matches its line.
lastYear = repmat(2020, 1, 5);               % [2020 2020 2020 2020 2020]
lastValue = population(end, :);              % last row = year 2020
repelLabels(gca, lastYear, lastValue, towns, ...
    'NudgeX', 0.5, 'HorizontalAlignment', 'left', 'Direction', 'y', ...
    'Color', lines(5));

%% Right panel: line up labels at the top
nexttile
plot(day, level)
hold on                                      % keep the line when adding points
scatter(eventDay, eventLevel, 25, 'filled')
hold off
xlim([0 366])
ylim([0.5 4.5])
xlabel('Day of the year')
ylabel('River level (m)')
title('Labels aligned at the top')

% Every label starts at y = 4 ('NudgeY' = 4 - level of the event), sits
% on that line ('VerticalAlignment','bottom') and may only move sideways.
repelLabels(gca, eventDay, eventLevel, eventName, ...
    'NudgeY', 4 - eventLevel, 'VerticalAlignment', 'bottom', ...
    'Direction', 'x', 'MaxDistance', Inf);
