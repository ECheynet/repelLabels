function [hText,hLine,hBox] = repelLabels(varargin)
%REPELLABELS Label the points of a 2-D plot without overlapping labels.
%
%   repelLabels is a MATLAB adaptation of ggrepel, the R package written by
%   Kamil Slowikowski (https://ggrepel.slowkow.com). The idea, the option
%   names and the examples all come from ggrepel. Please credit ggrepel if
%   this function is useful to you.
%
%   repelLabels(x,y,labels) writes labels(k) next to the point (x(k),y(k))
%   in the current axes. Each label goes to the free position nearest to
%   its point: labels do not overlap each other, the data points or the
%   edges of the axes. If a label has to move away from its point, a thin
%   "leader line" joins them. The line starts at the edge of the marker.
%
%   repelLabels(ax,x,y,labels) works in the axes ax instead of the current
%   axes (gca).
%
%   repelLabels(...,Name,Value) changes the options listed below.
%
%   [hText,hLine,hBox] = repelLabels(...) returns the labels, the leader
%   lines and the label boxes as graphics objects. Entry k belongs to
%   point k. isgraphics(hText) tells which labels were drawn.
%
%   INPUTS
%   x, y    Coordinates of the N points (vectors with N elements).
%   labels  N labels: a string array, a cell array of character vectors or
%           a numeric vector. An empty label ("") leaves its point without
%           a label, but the other labels still keep away from the point.
%
%   OPTIONS (Name,Value pairs). Distances are in screen pixels.
%   The name of the corresponding ggrepel argument is given in brackets.
%
%   Text
%   'FontSize'            Font size in points, one value or one per label.
%                         Default: 10. [size]
%   'Color'               Colour of the labels: a name such as 'red', an
%                         RGB triplet such as [1 0 0], or an N-by-3 matrix
%                         with one colour per label. Default: dark grey.
%                         [colour]
%   'Interpreter'         'none', 'tex' or 'latex'. Default: 'none'. [parse]
%   'HorizontalAlignment' 'left', 'center' or 'right': which part of the
%                         label starts at the (nudged) point. It also
%                         justifies labels with several lines.
%                         Default: 'center'. [hjust]
%   'VerticalAlignment'   'bottom', 'middle' or 'top'. Default: 'middle'.
%                         [vjust]
%   Any other text property, such as 'FontWeight','bold', is passed on to
%   the labels.
%
%   Boxes around the labels (like geom_label_repel)
%   'Box'                 true draws a rounded box behind each label.
%                         Default: false.
%   'BackgroundColor'     Colour inside the boxes. Default: 'w'. [fill]
%   'EdgeColor'           Colour of the box borders. Default: 'auto', the
%                         colour of the label.
%   'LabelPadding'        Space between the text and the border. Default: 3.
%                         [label.padding]
%
%   Placement
%   'BoxPadding'          Free space kept around each label. Default: 2.
%                         [box.padding]
%   'PointPadding'        Free space kept around each marker. Default: 0.
%                         [point.padding]
%   'PointRadius'         Radius of the markers, one value or one per point.
%                         Default: 'auto', read from the plotted markers.
%                         [point.size]
%   'RepelPoints'         false lets the labels cover the data points.
%                         Default: true. [point.size = NA]
%   'NudgeX', 'NudgeY'    Shift the starting position of the labels, in
%                         data units, one value or one per label.
%                         Default: 0. [nudge_x, nudge_y]
%   'Direction'           'both', 'x' (labels move only left or right) or
%                         'y' (labels move only up or down).
%                         Default: 'both'. [direction]
%   'XLim', 'YLim'        Area where the labels may go, in data units, as
%                         [min max]. NaN means "no limit on this side".
%                         Default: the axes limits. [xlim, ylim]
%   'MaxDistance'         How far a label may move from its starting
%                         position. Default: 100. Use Inf for no limit.
%   'Priority'            One score per label. Labels with higher scores
%                         are placed first, so they stay closer to their
%                         points. Default: 0 (the order of the inputs).
%   'ShowAll'             true draws every label, even when it has to
%                         overlap something. Default: false, labels that do
%                         not fit are left out. [max.overlaps = Inf]
%
%   Leader lines
%   'MinSegmentLength'    Draw a line only when it would be longer than
%                         this. Use 0 to always draw lines and Inf to never
%                         draw them. Default: 6. [min.segment.length]
%   'SegmentColor'        Default: 'auto', the colour of the label.
%                         [segment.colour]
%   'SegmentWidth'        Line width in points. Default: 0.5. [segment.size]
%
%   EXAMPLE
%       x = [1.0 1.1 1.2 1.25];
%       y = [2.0 2.1 2.0 2.05];
%       scatter(x,y,30,'filled')
%       repelLabels(x,y,["Station A" "Station B" "Station C" "Station D"])
%
%   See Example1_Basics.m to Example6_WordCloud.m for more.
%
%   HOW IT WORKS
%   ggrepel moves all labels at once with a simulation of repelling
%   forces. repelLabels is simpler: it places the labels one at a time.
%   For each label, it tries positions at increasing distances from the
%   preferred position and keeps the first one that is free. A pixel map
%   of what is already taken (an occupancy grid) makes this test fast,
%   even with thousands of points. Positions whose leader line would
%   cross a label or another line are avoided.
%   With 'Direction' 'x' or 'y', the labels first push each other apart
%   along that direction, so that they stay in the order of their points.
%
%   AUTHOR AND LICENSE
%   Etienne Cheynet, 2026. BSD 3-Clause License (see the file LICENSE).
%   https://github.com/ECheynet/repelLabels
%
%   NOTES
%   - Set the axes limits, the scales and the figure size BEFORE calling
%     repelLabels: the layout is computed for the plot as it is drawn.
%   - Labels are attached to the data, so they follow zooming, but a new
%     layout requires deleting the labels and calling repelLabels again:
%         h = [hText; hLine; hBox];
%         delete(h(isgraphics(h)))
%   - Labels, lines and boxes do not appear in legends.

%% 1. Read the inputs
% The axes are optional. Without them, the current axes (gca) are used.
if nargin > 0 && ~isnumeric(varargin{1}) && isscalar(varargin{1}) ...
        && isgraphics(varargin{1},'axes')
    ax = varargin{1};
    varargin(1) = [];
else
    ax = gca;
end
if numel(varargin) < 3
    error('repelLabels:NotEnoughInputs', ...
        'Call repelLabels(x,y,labels) or repelLabels(ax,x,y,labels).');
end
x = varargin{1};
y = varargin{2};
labels = varargin{3};
optionList = varargin(4:end);

if any(get(ax,'View') ~= [0 90])
    error('repelLabels:Not2D','repelLabels only works on 2-D plots.');
end
if ~isnumeric(x) || ~isnumeric(y) || ~isreal(x) || ~isreal(y)
    error('repelLabels:Coordinates','x and y must be real numbers.');
end
x = double(x(:));          % (:) turns any vector into a column
y = double(y(:));
N = numel(x);
labels = textToCell(labels);
if numel(y) ~= N || numel(labels) ~= N
    error('repelLabels:InputSize', ...
        'x, y and labels must have the same number of elements.');
end

%% 2. Read the options
p = inputParser;
p.FunctionName = 'repelLabels';
p.KeepUnmatched = true;    % unknown options are passed on to the labels
isDistance = @(v) isnumeric(v) && isscalar(v) && isreal(v) && v >= 0;
isOnePerLabel = @(v) isnumeric(v) && isreal(v) && (isscalar(v) || numel(v) == N);
isTrueFalse = @(v) isscalar(v) && (islogical(v) || isnumeric(v));
isLimit = @(v) isempty(v) || (isnumeric(v) && numel(v) == 2);

p.addParameter('FontSize',10,@(v) isOnePerLabel(v) && all(v(:) > 0));
p.addParameter('Color',[0.15 0.15 0.15]);
p.addParameter('Interpreter','none');
p.addParameter('HorizontalAlignment','center');
p.addParameter('VerticalAlignment','middle');
p.addParameter('Box',false,isTrueFalse);
p.addParameter('BackgroundColor','w');
p.addParameter('EdgeColor','auto');
p.addParameter('LabelPadding',3,isDistance);
p.addParameter('BoxPadding',2,isDistance);
p.addParameter('PointPadding',0,isDistance);
p.addParameter('PointRadius','auto');
p.addParameter('RepelPoints',true,isTrueFalse);
p.addParameter('NudgeX',0,isOnePerLabel);
p.addParameter('NudgeY',0,isOnePerLabel);
p.addParameter('Direction','both');
p.addParameter('XLim',[],isLimit);
p.addParameter('YLim',[],isLimit);
p.addParameter('MaxDistance',100,isDistance);
p.addParameter('Priority',0,isOnePerLabel);
p.addParameter('ShowAll',false,isTrueFalse);
p.addParameter('MinSegmentLength',6,isDistance);
p.addParameter('SegmentColor','auto');
p.addParameter('SegmentWidth',0.5,@(v) isDistance(v) && v > 0);
p.parse(optionList{:});
opt = p.Results;

opt.Interpreter = validatestring(opt.Interpreter,{'none','tex','latex'});
opt.HorizontalAlignment = validatestring(opt.HorizontalAlignment,{'left','center','right'});
opt.VerticalAlignment = validatestring(opt.VerticalAlignment,{'bottom','middle','top'});
opt.Direction = validatestring(opt.Direction,{'both','x','y'});
opt.Box = logical(opt.Box);
opt.RepelPoints = logical(opt.RepelPoints);
opt.ShowAll = logical(opt.ShowAll);

% Options that may hold one value per label become N-by-1 columns.
fontSize = onePerLabel(opt.FontSize,N);
priority = onePerLabel(opt.Priority,N);
nudge = [onePerLabel(opt.NudgeX,N), onePerLabel(opt.NudgeY,N)];
textColor = colorPerLabel(opt.Color,N);
segmentColor = colorPerLabel(opt.SegmentColor,N);
edgeColor = colorPerLabel(opt.EdgeColor,N);
if isequal(opt.SegmentColor,'auto'), segmentColor = textColor; end
if isequal(opt.EdgeColor,'auto'),    edgeColor = textColor;    end

% Other text properties given by the user, as a list {name1,value1,...}.
extraTextOptions = reshape([fieldnames(p.Unmatched), struct2cell(p.Unmatched)].',1,[]);

hText = gobjects(N,1);
hLine = gobjects(N,1);
hBox = gobjects(N,1);

%% 3. Describe the plot in pixels
% Text has a fixed size on screen, whatever the axes limits, so all the
% geometry below is done in pixels.
drawnow                                     % let MATLAB finish the layout
% Freeze the axes limits: the layout is only valid for these limits, and
% MATLAB would otherwise be free to change them when the leader lines are
% added.
set(ax,'XLimMode','manual','YLimMode','manual')
T = pixelTransform(ax);
xLimits = get(ax,'XLim');
yLimits = get(ax,'YLim');
visible = x >= xLimits(1) & x <= xLimits(2) & y >= yLimits(1) & y <= yLimits(2);

pointPx = dataToPixels(T,[x y]);            % the points
homePx = dataToPixels(T,[x y] + nudge);     % preferred label positions
region = labelRegion(T,xLimits,yLimits,opt);

if ischar(opt.PointRadius) || isstring(opt.PointRadius)    % 'auto'
    markerRadiusPx = findMarkerRadius(ax,x,y);
else
    markerRadiusPx = opt.PointRadius;
end
% Leader lines start at the edge of the marker, plus the point padding.
lineStartRadius = onePerLabel(markerRadiusPx,N) + opt.PointPadding;

hasText = ~cellfun(@isempty,strtrim(labels));
toPlace = find(hasText & visible & all(isfinite(homePx),2));
if isempty(toPlace)
    return
end

%% 4. Measure the size of each label
% Each label is written once, invisible, to measure its size in pixels.
margin = opt.LabelPadding*opt.Box;          % space inside the box, if any
labelSize = nan(N,2);                       % [width height] of the label
textOffset = nan(N,2);                      % text anchor -> lower-left corner
probe = gobjects(N,1);
for k = toPlace.'
    probe(k) = createLabel(ax,[0 0],labels{k},fontSize(k),textColor{k}, ...
        opt,extraTextOptions,'off');
end
drawnow
for k = toPlace.'
    extent = get(probe(k),'Extent');        % [left bottom width height]
    textOffset(k,:) = extent(1:2);          % the anchor was at (0,0)
    labelSize(k,:) = extent(3:4) + 2*margin;
end
delete(probe(toPlace))

%% 5. Find a free place for each label, one label at a time
% The area where labels may go is seen as a grid of pixels (an "occupancy
% grid"), stored in "scene". A pixel is marked as taken when a point, a
% label (plus its padding) or a leader line covers it. A label may only go
% where all its pixels are free. Rectangles are [left bottom right top].
pad = opt.BoxPadding;
grow = [-pad -pad pad pad];                 % adds the padding around a box
scene = emptyScene(region);
if opt.RepelPoints
    r = lineStartRadius(visible);
    pointBoxes = [pointPx(visible,:) - r, pointPx(visible,:) + r];
    scene.taken = markBoxes(scene.taken,pointBoxes + grow,scene.origin);
    scene.takenSum = summedArea(scene.taken);
end

% All the moves that a label may make, sorted from the shortest.
search = candidateMoves(region,opt);

% Preferred box of each label (before any move).
homeBox = nan(N,4);
for k = toPlace.'
    homeBox(k,:) = alignBox(homePx(k,:),labelSize(k,:),opt);
end
% When labels may move along one direction only, first push them apart
% along that direction, so that they keep the order of their points.
if ~strcmp(opt.Direction,'both') && numel(toPlace) > 1
    homeBox(toPlace,:) = spreadAlongDirection(homeBox(toPlace,:),region,opt);
end

% Labels with a higher priority are placed first (ties: input order).
[~,placementOrder] = sortrows([-priority(toPlace), toPlace]);
labelBox = nan(N,4);
for k = toPlace(placementOrder).'
    labelBox(k,:) = findLabelBox(homeBox(k,:),pointPx(k,:),lineStartRadius(k), ...
        search,scene,region,opt);
    if any(isnan(labelBox(k,:)))
        continue                            % no free place: no label
    end
    % Mark the new label (and its leader line) as taken.
    scene.taken = markBoxes(scene.taken,labelBox(k,:) + grow,scene.origin);
    scene.takenSum = summedArea(scene.taken);
    scene.labels = markBoxes(scene.labels,labelBox(k,:),scene.origin);
    [lineStart,lineEnd,hasLine] = leaderLine(labelBox(k,:),pointPx(k,:), ...
        lineStartRadius(k),opt.MinSegmentLength);
    if hasLine
        scene.lineStarts(end+1,:) = lineStart;
        scene.lineEnds(end+1,:) = lineEnd;
        scene.lines = markSegment(scene.lines,lineStart,lineEnd,scene.origin);
        scene.linesSum = summedArea(scene.lines);
    end
end

%% 6. Draw the lines, then the boxes, then the text (so the text is on top)
placed = find(all(isfinite(labelBox),2));
for k = placed.'
    [lineStart,lineEnd,hasLine] = leaderLine(labelBox(k,:),pointPx(k,:), ...
        lineStartRadius(k),opt.MinSegmentLength);
    if hasLine
        xy = pixelsToData(T,[lineStart; lineEnd]);
        hLine(k) = line('Parent',ax,'XData',xy(:,1),'YData',xy(:,2), ...
            'Color',segmentColor{k},'LineWidth',opt.SegmentWidth, ...
            'HandleVisibility','off');
    end
end
if opt.Box
    for k = placed.'
        hBox(k) = drawRoundedBox(ax,T,labelBox(k,:),opt.BackgroundColor,edgeColor{k});
    end
end
for k = placed.'
    anchor = labelBox(k,1:2) + margin - textOffset(k,:);
    hText(k) = createLabel(ax,anchor,labels{k},fontSize(k),textColor{k}, ...
        opt,extraTextOptions,'on');
    set(hText(k),'Units','data')            % keep the label attached to the data
end
end


%% ------------------------------------------------------------------------
%  Local functions
%  ------------------------------------------------------------------------

function box = findLabelBox(homeBox,point,lineStartRadius,search,scene,region,opt)
% Return the free box nearest to homeBox, or [NaN NaN NaN NaN].
% Candidate boxes are homeBox moved by each row of search.moves. The moves
% are sorted by length, so the first free candidate is the nearest one.
pad = opt.BoxPadding;
slack = 30;           % pixels: a label may move a bit further to avoid
                      % crossing another label or another leader line
boxes = homeBox + [search.moves search.moves];      % all the candidates

% Rule 1: the label stays inside the allowed region.
inside = boxes(:,1) >= region(1) + pad & boxes(:,2) >= region(2) + pad ...
       & boxes(:,3) <= region(3) - pad & boxes(:,4) <= region(4) - pad;
% Rule 2: the label covers no taken pixel (points, labels, padding).
takenPixels = countInBoxes(scene.takenSum,boxes,scene.origin);
free = find(inside & takenPixels == 0);

if isempty(free)
    box = nan(1,4);                         % no free place: no label...
    if opt.ShowAll                          % ...unless 'ShowAll' is true:
        candidates = find(inside);          % then overlap as little as possible
        if isempty(candidates)
            box = homeBox;
        else
            [~,best] = min(takenPixels(candidates));
            box = boxes(candidates(best),:);
        end
    end
    return
end

% Rule 3 (preferred): the leader line crosses no label and no other line.
% Look for it among the free boxes at most "slack" pixels further away.
near = free(search.lengths(free) <= search.lengths(free(1)) + slack);
clearRows = near(leaderLinesAreClear(boxes(near,:),point,lineStartRadius,scene,opt));
if isempty(clearRows)
    box = boxes(free(1),:);                 % free, but its line crosses something
else
    box = boxes(clearRows(1),:);
end
end


function ok = leaderLinesAreClear(boxes,point,lineStartRadius,scene,opt)
% ok(i) is true when candidate box i does not cover an existing leader
% line, and when its own leader line (if any) crosses no label and no line.
[lineStart,lineEnd,hasLine] = leaderLine(boxes,point,lineStartRadius,opt.MinSegmentLength);

% Does the box cover a leader line drawn before?
coversLine = countInBoxes(scene.linesSum,boxes,scene.origin) > 0;

% Does the new line pass over a label? Test 15 points along the line.
hitsLabel = false(size(boxes,1),1);
for t = (1:15)/16
    hitsLabel = hitsLabel | isMarked(scene.labels, ...
        lineStart + t*(lineEnd - lineStart),scene.origin);
end

% Does the new line cross a line drawn before?
crossesLine = any(segmentsCross(lineStart,lineEnd,scene.lineStarts,scene.lineEnds),2);

ok = ~coversLine & (~hasLine | ~(hitsLabel | crossesLine));
end


function [lineStart,lineEnd,hasLine] = leaderLine(boxes,point,startRadius,minLength)
% Leader line from the edge of the marker to the nearest point of each box.
lineEnd = min(max(point,boxes(:,1:2)),boxes(:,3:4));   % nearest point of the box
delta = lineEnd - point;
distance = hypot(delta(:,1),delta(:,2));
lineStart = point + startRadius*delta./distance;     % on the marker edge
hasLine = distance - startRadius > minLength;
end


%% Occupancy grid ---------------------------------------------------------
% The grid has one cell per pixel of the region where labels may go. Row 1
% is the bottom row of pixels, column 1 the left column.

function scene = emptyScene(region)
% An occupancy grid where nothing is taken yet.
gridSize = ceil([region(4) - region(2), region(3) - region(1)]);  % [rows columns]
scene.origin = region(1:2);           % pixel position of the lower-left corner
scene.taken = false(gridSize);        % points and labels, with their padding
scene.labels = false(gridSize);       % labels only
scene.lines = false(gridSize);        % leader lines only
scene.takenSum = summedArea(scene.taken);
scene.linesSum = summedArea(scene.lines);
scene.lineStarts = zeros(0,2);        % ends of the leader lines drawn so far
scene.lineEnds = zeros(0,2);
end


function grid = markBoxes(grid,boxes,origin)
% Mark the cells covered by each box.
[r1,r2,c1,c2] = cellRange(boxes,origin,size(grid));
for k = 1:size(boxes,1)
    grid(r1(k):r2(k),c1(k):c2(k)) = true;   % nothing happens if r1 > r2
end
end


function grid = markSegment(grid,lineStart,lineEnd,origin)
% Mark the cells crossed by a line, using one point every half pixel.
n = ceil(2*norm(lineEnd - lineStart)) + 1;
t = linspace(0,1,n).';
points = lineStart + t.*(lineEnd - lineStart);
[index,~] = cellIndex(size(grid),points,origin);
grid(index) = true;
end


function marked = isMarked(grid,points,origin)
% marked(i) is true when the cell under points(i,:) is marked.
[index,valid] = cellIndex(size(grid),points,origin);
marked = false(size(points,1),1);
marked(valid) = grid(index);
end


function [index,valid] = cellIndex(gridSize,points,origin)
% Linear index of the cell under each point. valid is false for points
% outside the grid (and for NaN), which get no index.
col = floor(points(:,1) - origin(1)) + 1;
row = floor(points(:,2) - origin(2)) + 1;
valid = col >= 1 & col <= gridSize(2) & row >= 1 & row <= gridSize(1);
index = sub2ind(gridSize,row(valid),col(valid));
end


function [r1,r2,c1,c2] = cellRange(boxes,origin,gridSize)
% Rows r1:r2 and columns c1:c2 of the cells covered by each box: a cell is
% covered when its centre is inside the box. r1 > r2 or c1 > c2 means
% that the box covers no cell. Values stay between 0 and gridSize + 1.
c1 = floor(boxes(:,1) - origin(1) + 0.5) + 1;
c2 = ceil(boxes(:,3) - origin(1) + 0.5) - 1;
r1 = floor(boxes(:,2) - origin(2) + 0.5) + 1;
r2 = ceil(boxes(:,4) - origin(2) + 0.5) - 1;
c1 = min(max(c1,1),gridSize(2) + 1);
c2 = max(min(c2,gridSize(2)),0);
r1 = min(max(r1,1),gridSize(1) + 1);
r2 = max(min(r2,gridSize(1)),0);
end


function S = summedArea(grid)
% Summed-area table: S(i+1,j+1) is the number of marked cells in
% grid(1:i,1:j). With it, the number of marked cells in any rectangle
% needs only 4 values, whatever the size of the rectangle.
S = zeros(size(grid) + 1);
S(2:end,2:end) = cumsum(cumsum(grid,1),2);
end


function count = countInBoxes(S,boxes,origin)
% Number of marked cells inside each box, read from the summed-area table.
[r1,r2,c1,c2] = cellRange(boxes,origin,size(S) - 1);
at = @(r,c) S(sub2ind(size(S),r,c));
count = at(r2+1,c2+1) - at(r1,c2+1) - at(r2+1,c1) + at(r1,c1);
count(r1 > r2 | c1 > c2) = 0;
end


%% Geometry ---------------------------------------------------------------

function crosses = segmentsCross(a1,a2,b1,b2)
% crosses(i,j) is true when segment a1(i,:)-a2(i,:) crosses segment
% b1(j,:)-b2(j,:): the two ends of each segment lie on opposite sides of
% the other segment. The side is given by the sign of a cross product.
ax1 = a1(:,1); ay1 = a1(:,2); ax2 = a2(:,1); ay2 = a2(:,2);         % columns
bx1 = b1(:,1).'; by1 = b1(:,2).'; bx2 = b2(:,1).'; by2 = b2(:,2).'; % rows
side1 = (ax2-ax1).*(by1-ay1) - (ay2-ay1).*(bx1-ax1);
side2 = (ax2-ax1).*(by2-ay1) - (ay2-ay1).*(bx2-ax1);
side3 = (bx2-bx1).*(ay1-by1) - (by2-by1).*(ax1-bx1);
side4 = (bx2-bx1).*(ay2-by1) - (by2-by1).*(ax2-bx1);
crosses = side1.*side2 < 0 & side3.*side4 < 0;
end


function boxes = spreadAlongDirection(boxes,region,opt)
% Used when 'Direction' is 'x' or 'y'. Labels that overlap push each other
% apart along that direction, a little at each step (like the repelling
% forces of ggrepel), until no two labels overlap. Labels keep their
% order, so their leader lines do not cross.
if strcmp(opt.Direction,'x'), d = 1; else, d = 2; end
o = 3 - d;                                  % the other direction
pad = opt.BoxPadding;
n = size(boxes,1);
centre = (boxes(:,d) + boxes(:,d+2))/2;
half = (boxes(:,d+2) - boxes(:,d))/2;

% Two labels can only collide if they overlap in the other direction.
canCollide = boxes(:,o) < boxes(:,o+2).' + pad & boxes(:,o+2) > boxes(:,o).' - pad;
canCollide(logical(eye(n))) = false;
% side(i,j) is +1 if label i stays after label j, and -1 if before.
side = sign(centre - centre.');
inputOrder = sign((1:n).' - (1:n));         % to separate equal positions
side(side == 0) = inputOrder(side == 0);
% Each label must stay inside the region.
lowest = region(d) + pad + half;
highest = region(d+2) - pad - half;

for iteration = 1:1000
    % Overlap of every pair of labels (positive = too close).
    overlap = half + half.' + pad + 1 - abs(centre - centre.');
    overlap(~canCollide) = 0;
    if all(overlap(:) <= 0.5)
        break
    end
    % Each label of an overlapping pair moves away by half the overlap.
    centre = centre + sum(max(overlap,0).*side,2)/2;
    centre = min(max(centre,lowest),highest);
end
boxes(:,d) = centre - half;
boxes(:,d+2) = centre + half;
end


function search = candidateMoves(region,opt)
% All the moves (in pixels) that a label may make, shortest first.
maxDistance = min(opt.MaxDistance,hypot(region(3)-region(1),region(4)-region(2)));
step = max(1,maxDistance/150);              % at most about 71,000 moves
n = floor(maxDistance/step);
[dx,dy] = meshgrid((-n:n)*step);
moves = [dx(:) dy(:)];
switch opt.Direction
    case 'x', keep = moves(:,2) == 0;       % left or right only
    case 'y', keep = moves(:,1) == 0;       % up or down only
    otherwise, keep = true(size(moves,1),1);
end
lengths = hypot(moves(:,1),moves(:,2));
keep = keep & lengths <= maxDistance;
moves = moves(keep,:);
lengths = lengths(keep);
% Shortest first. For equal lengths, prefer up, then right.
[~,order] = sortrows([lengths, -moves(:,2), -moves(:,1)]);
search.moves = moves(order,:);
search.lengths = lengths(order);
search.radius = maxDistance;
end


function box = alignBox(anchor,boxSize,opt)
% Box of size boxSize placed at anchor according to the alignment options.
switch opt.HorizontalAlignment
    case 'left',  left = anchor(1);
    case 'right', left = anchor(1) - boxSize(1);
    otherwise,    left = anchor(1) - boxSize(1)/2;
end
switch opt.VerticalAlignment
    case 'bottom', bottom = anchor(2);
    case 'top',    bottom = anchor(2) - boxSize(2);
    otherwise,     bottom = anchor(2) - boxSize(2)/2;
end
box = [left, bottom, left + boxSize(1), bottom + boxSize(2)];
end


function h = createLabel(ax,positionPx,str,fontSize,color,opt,extra,visibility)
% Write one label at a position given in pixels.
h = text('Parent',ax,'Units','pixels','Position',[positionPx 0], ...
    'String',str,'FontName',get(ax,'FontName'),'FontSize',fontSize, ...
    'Color',color,'Interpreter',opt.Interpreter, ...
    'HorizontalAlignment',opt.HorizontalAlignment, ...
    'VerticalAlignment','bottom','Clipping','off', ...
    'HandleVisibility','off','Visible',visibility,extra{:});
end


function h = drawRoundedBox(ax,T,box,faceColor,edgeColor)
% Draw a box with rounded corners (radius 3 pixels) behind a label.
corners = pixelsToData(T,[box(1:2); box(3:4)]);
lower = min(corners,[],1);
upper = max(corners,[],1);
curvature = min(1,2*3./(box(3:4) - box(1:2)));
h = rectangle('Parent',ax,'Position',[lower, upper - lower], ...
    'Curvature',curvature,'FaceColor',faceColor,'EdgeColor',edgeColor, ...
    'LineWidth',0.5,'HandleVisibility','off');
end


function T = pixelTransform(ax)
% Find where the corners of the axes limits are on the screen, in pixels.
% A temporary invisible text object does the conversion. This takes care
% of 'axis equal', reversed axes, etc.
xLimits = get(ax,'XLim');
yLimits = get(ax,'YLim');
if ~isnumeric(xLimits) || ~isnumeric(yLimits)
    error('repelLabels:NumericAxes','repelLabels needs numeric x and y axes.');
end
T.isLog = [strcmp(get(ax,'XScale'),'log'), strcmp(get(ax,'YScale'),'log')];
T.dataLow = [xLimits(1) yLimits(1)];
T.dataHigh = [xLimits(2) yLimits(2)];
if any(T.dataLow(T.isLog) <= 0)
    error('repelLabels:LogLimits','Logarithmic axes need positive limits.');
end

probe = text('Parent',ax,'Units','data','Position',[T.dataLow 0], ...
    'Visible','off','HandleVisibility','off');
set(probe,'Units','pixels');
low = get(probe,'Position');
set(probe,'Units','data','Position',[T.dataHigh 0]);
set(probe,'Units','pixels');
high = get(probe,'Position');
delete(probe)

T.pixelLow = low(1:2);
T.pixelHigh = high(1:2);
if any(~isfinite([T.pixelLow T.pixelHigh])) || any(T.pixelLow == T.pixelHigh)
    error('repelLabels:PlotSize','The axes are too small to hold labels.');
end
T.dataLow(T.isLog) = log10(T.dataLow(T.isLog));
T.dataHigh(T.isLog) = log10(T.dataHigh(T.isLog));
T.plotBox = [min(T.pixelLow,T.pixelHigh), max(T.pixelLow,T.pixelHigh)];
end


function px = dataToPixels(T,xy)
% Convert data coordinates (one point per row) to pixels.
logValues = xy(:,T.isLog);
logValues(logValues <= 0) = NaN;            % cannot be shown on a log axis
xy(:,T.isLog) = log10(logValues);
px = T.pixelLow + (xy - T.dataLow)./(T.dataHigh - T.dataLow).*(T.pixelHigh - T.pixelLow);
end


function xy = pixelsToData(T,px)
% Convert pixels (one point per row) to data coordinates.
xy = T.dataLow + (px - T.pixelLow)./(T.pixelHigh - T.pixelLow).*(T.dataHigh - T.dataLow);
xy(:,T.isLog) = 10.^xy(:,T.isLog);
end


function region = labelRegion(T,xLimits,yLimits,opt)
% Rectangle (pixels) where labels may go: the axes, or the part of the
% axes given by the 'XLim' and 'YLim' options.
userX = opt.XLim;
userY = opt.YLim;
if isempty(userX), userX = xLimits; end
if isempty(userY), userY = yLimits; end
userX = double(userX(:));
userY = double(userY(:));
userX(~isfinite(userX)) = xLimits(~isfinite(userX));
userY(~isfinite(userY)) = yLimits(~isfinite(userY));
corners = dataToPixels(T,[userX userY]);
region = [max(min(corners,[],1),T.plotBox(1:2)), min(max(corners,[],1),T.plotBox(3:4))];
if any(~isfinite(region)) || region(3) <= region(1) || region(4) <= region(2)
    error('repelLabels:Region','XLim and YLim leave no room for labels.');
end
end


function radius = findMarkerRadius(ax,x,y)
% Estimate the radius (pixels) of the markers drawn at the points.
% Marker sizes are given in points (1/72 inch).
pixelsPerPoint = get(groot,'ScreenPixelsPerInch')/72;
scatters = findobj(ax,'-depth',1,'Type','scatter');
plotLines = findobj(ax,'-depth',1,'Type','line');

% Best case: a scatter plot of exactly these points (one size per point).
for s = scatters.'
    if isequaln(double(s.XData(:)),x) && isequaln(double(s.YData(:)),y)
        % SizeData is the marker AREA in points^2.
        radius = (sqrt(double(s.SizeData(:)))/2 + s.LineWidth/2)*pixelsPerPoint;
        return
    end
end

% Otherwise: the largest marker found in the axes.
radiusPoints = 2;                           % if there is no marker at all
for s = scatters.'
    radiusPoints = max(radiusPoints,sqrt(max(double(s.SizeData(:))))/2 + s.LineWidth/2);
end
for L = plotLines.'
    if ~strcmp(L.Marker,'none')
        diameter = L.MarkerSize;            % MarkerSize is a diameter
        if strcmp(L.Marker,'.'), diameter = diameter/3; end
        radiusPoints = max(radiusPoints,diameter/2 + L.LineWidth/2);
    end
end
radius = radiusPoints*pixelsPerPoint;
end


function c = textToCell(labels)
% Convert labels (numbers, strings or characters) to a column cell array.
if isnumeric(labels) || islogical(labels)
    labels = string(labels);
end
if isstring(labels)
    labels(ismissing(labels)) = "";
    c = cellstr(labels(:));
elseif ischar(labels)
    c = cellstr(labels);
elseif iscellstr(labels)
    c = labels(:);
else
    error('repelLabels:Labels', ...
        'labels must be a string array or a cell array of character vectors.');
end
end


function v = onePerLabel(v,N)
% Turn a scalar or a vector into an N-by-1 column.
v = double(v(:));
if isscalar(v)
    v = repmat(v,N,1);
end
end


function c = colorPerLabel(color,N)
% Return an N-by-1 cell array with one colour per label. An N-by-3 matrix
% gives one colour per label; anything else is used for all labels.
if isnumeric(color) && size(color,1) == N && size(color,2) == 3 && N > 1
    c = num2cell(color,2);
else
    c = repmat({color},N,1);
end
end

