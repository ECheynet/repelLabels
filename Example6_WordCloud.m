%% Example 6 - A word cloud
% A playful use of repelLabels, after the "Word cloud" example of ggrepel:
% all the words start at the same point (0,0) and push each other away.
% The most frequent words are placed first, so they end up in the middle.
%
% Files needed in the same folder: repelLabels.m.

%% 1. Words and how often they appear (made-up counts)
words = ["labels" "repel" "ggrepel" "MATLAB" "overlap" "text" "points" ...
    "segments" "nudge" "padding" "priority" "direction" "box" "font" ...
    "colour" "data" "figure" "tiledlayout" "gca" "scatter" "axes" ...
    "pixels" "legend" "limits" "plot" "line" "string" "layout" "free" "search"];
nWords = numel(words);
count = (nWords:-1:1).^1.3;              % the first word is the most frequent

% Font size from 8 (rarest word) to 28 points (most frequent word).
fontSize = 8 + 20*(count - min(count))/(max(count) - min(count));

% Colours: the 7 default MATLAB colours, used in turn.
palette = lines(7);
colors = palette(mod(0:nWords-1, 7) + 1, :);   % rows 1,2,...,7,1,2,...

%% 2. An empty plot without axes
figure
set(gcf, 'Color', 'w', 'Position', [100 100 700 450])
axis off                                 % hide the axes (also creates them)
xlim([-1 1])
ylim([-1 1])

%% 3. All words at (0,0)
% 'RepelPoints', false:     the point (0,0) itself is not an obstacle
% 'MinSegmentLength', Inf:  no leader lines
% 'MaxDistance', Inf:       words may go anywhere in the axes
% 'Priority', count:        frequent words are placed first, in the middle
x = zeros(1, nWords);
y = zeros(1, nWords);
repelLabels(gca, x, y, words, 'FontSize', fontSize, 'Color', colors, ...
    'Priority', count, 'RepelPoints', false, 'MinSegmentLength', Inf, ...
    'MaxDistance', Inf, 'BoxPadding', 1);
