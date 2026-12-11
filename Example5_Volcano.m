%% Example 5 - Volcano plot: label a few points among thousands
% A volcano plot is a common figure in biology, and a common use of
% ggrepel: thousands of genes are drawn, and only the most significant
% ones are labelled. The labels keep away from ALL the points, including
% the points without a label ("Hide some of the labels, but repel from
% all data points" in the ggrepel examples).
%
% The data are random numbers, not real genes.
% Files needed in the same folder: repelLabels.m.

%% 1. Fictitious data for 2000 genes
rng(1)                                   % same random numbers at every run
nGenes = 2000;
foldChange = 0.6*randn(nGenes, 1);       % log2 fold change, mostly near 0
changed = randperm(nGenes, 40);          % 40 genes really change...
foldChange(changed) = foldChange(changed) + sign(randn(40, 1)).*(1.2 + rand(40, 1));
standardError = 0.25 + 0.1*rand(nGenes, 1);
z = foldChange./standardError;
pValue = erfc(abs(z)/sqrt(2));           % two-sided p-value of a normal test
minusLogP = -log10(pValue);              % the y axis of a volcano plot
geneName = compose("Gene%04d", (1:nGenes)');

%% 2. Choose the genes to label: the 20 smallest p-values
[~, order] = sort(pValue);               % order(1) = index of the smallest p-value
top20 = order(1:20);

labels = strings(nGenes, 1);             % 2000 empty labels ("")
labels(top20) = geneName(top20);         % fill in only 20 of them

% Colour of the points: red if significant, grey otherwise.
significant = abs(foldChange) > 1 & pValue < 1e-6;
pointColor = repmat([0.75 0.75 0.75], nGenes, 1);   % one grey row per gene
pointColor(significant, :) = repmat([0.85 0.1 0.1], nnz(significant), 1);

%% 3. The plot
figure
set(gcf, 'Color', 'w', 'Position', [100 100 800 600])
scatter(foldChange, minusLogP, 12, pointColor, 'filled')
xlim([-4 4])
ylim([0 1.15*max(minusLogP)])            % 15% of room above the highest point
xlabel('log_2 fold change')
ylabel('-log_{10} p-value')
title('Volcano plot: the 20 most significant genes')

% All 2000 genes are given to repelLabels, so that the labels avoid every
% point, but only 20 of them have a label. 'Priority' places the most
% significant genes first, so they get the best places.
repelLabels(gca, foldChange, minusLogP, labels, ...
    'FontSize', 9, 'Priority', minusLogP);
