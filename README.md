# repelLabels: ggrepel-style text labels for MATLAB

[![View repelLabels on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/FILE-EXCHANGE-ID)
[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=ECheynet/repelLabels&file=Example1_Basics.m)

`repelLabels` labels the points of a 2-D MATLAB plot so that **the labels do not overlap each other, the data points or the edges of the axes**. When a label has to move away from its point, a thin leader line joins them.

![ordinary text labels versus repelLabels](images/Example1_Basics.png)

> **Credit where it is due:** `repelLabels` is a MATLAB adaptation of
> [**ggrepel**](https://ggrepel.slowkow.com), the R package by
> **Kamil Slowikowski** and contributors. The idea, the option names and the
> examples all come from ggrepel. If this function is useful to you, please
> cite ggrepel (see [Citation](#citation)).

---

## Contents

- [Installation](#installation)
- [Quick start](#quick-start)
- [Examples](#examples)
- [Syntax](#syntax)
- [Options](#options)
- [How it works](#how-it-works)
- [Limitations](#limitations)
- [Requirements](#requirements)
- [Citation](#citation)
- [License](#license)

## Installation

Choose one:

- **MATLAB Add-On Explorer:** in MATLAB, open *Home > Add-Ons > Get Add-Ons*, search for `repelLabels` and click *Add*.
- **File Exchange:** download the files from the [File Exchange page](https://www.mathworks.com/matlabcentral/fileexchange/FILE-EXCHANGE-ID).
- **GitHub:** click *Code > Download ZIP*, or clone the repository:
  ```bash
  git clone https://github.com/ECheynet/repelLabels.git
  ```
  Then add the folder to the MATLAB path (`addpath`), or work inside it.
- **MATLAB Online:** click the *Open in MATLAB Online* badge above.

Only `repelLabels.m` is needed to use the function. The other files are examples.

## Quick start

```matlab
x = [1.0 1.1 1.2 1.25];
y = [2.0 2.1 2.0 2.05];

figure
scatter(x, y, 30, 'filled')
xlim([0.8 1.4])
ylim([1.8 2.3])
repelLabels(gca, x, y, ["Station A" "Station B" "Station C" "Station D"])
```

`gca` ("get current axes") is the plot just drawn. It can be left out: `repelLabels(x, y, labels)` also uses the current axes.

> **Important:** finish the plot first (axes limits, `axis equal`, log scales,
> titles, figure size), then call `repelLabels` last. Text has a fixed size on
> screen, so the labels are placed for the plot as it looks at that moment.

## Examples

Each example is a short, commented script written for readers who are new to MATLAB. It uses `figure`, `tiledlayout` / `nexttile` and `gca`, and no loops. To run one, open it and click **Run**, or type its name in the Command Window.

| Example | What it shows | ggrepel example it follows |
| --- | --- | --- |
| [`Example1_Basics`](Example1_Basics.m) | `text` against `repelLabels` on the same plot | Getting started |
| [`Example2_Gallery`](Example2_Gallery.m) | Six panels: default, hidden labels, labels over points, boxes coloured by group, labels kept in one area, leader lines always drawn | Hide some of the labels · Do not repel labels from data points · `geom_label_repel` · Limit labels to a specific area · Always (or never) draw line segments |
| [`Example3_NudgeAndDirection`](Example3_NudgeAndDirection.m) | Labels at the end of lines; labels lined up along the top of a plot | Expand the scale to make room for labels · Align labels on the top or bottom edge |
| [`Example4_PointSizes`](Example4_PointSizes.m) | A bubble chart (lines start at each bubble's edge); logarithmic axes | Repel labels from data points with different sizes · Modified coordinates |
| [`Example5_Volcano`](Example5_Volcano.m) | 20 labels among 2000 points, the most significant first | Hide some of the labels, but repel from all data points |
| [`Example6_WordCloud`](Example6_WordCloud.m) | All words start at (0,0) and push each other apart | Word cloud |

The ggrepel originals are on the [ggrepel examples page](https://ggrepel.slowkow.com/articles/examples). [`mtcarsData.m`](mtcarsData.m) returns the `mtcars` car data used by ggrepel (Examples 2 and 4).

<table>
<tr>
<td><img src="images/Example2_Gallery.png" alt="Gallery of options"></td>
<td><img src="images/Example3_NudgeAndDirection.png" alt="Labels at line ends and aligned at the top"></td>
</tr>
<tr>
<td><img src="images/Example5_Volcano.png" alt="Volcano plot"></td>
<td><img src="images/Example6_WordCloud.png" alt="Word cloud"></td>
</tr>
</table>

## Syntax

```matlab
repelLabels(x, y, labels)
repelLabels(ax, x, y, labels)
repelLabels(___, Name, Value)
[hText, hLine, hBox] = repelLabels(___)
```

| Input / output | Description |
| --- | --- |
| `ax` | Axes to label (optional, default `gca`). |
| `x`, `y` | Coordinates of the N points. |
| `labels` | N labels: string array, cell array of character vectors, or numbers. An empty label `""` leaves its point without a label, but the other labels still avoid that point. |
| `hText`, `hLine`, `hBox` | Labels, leader lines and boxes, as graphics objects. Entry `k` belongs to point `k`. `isgraphics(hText)` is true for the labels that were drawn. |

## Options

Distances are in screen pixels. The last column gives the closest ggrepel argument.

| Option | Meaning | Default | ggrepel |
| --- | --- | --- | --- |
| `'FontSize'` | Font size in points, one value or one per label | `10` | `size` |
| `'Color'` | Label colour: a name, an RGB triplet, or an N-by-3 matrix (one colour per label) | dark grey | `colour` |
| `'Interpreter'` | `'none'`, `'tex'` or `'latex'` | `'none'` | `parse` |
| `'HorizontalAlignment'` | `'left'`, `'center'` or `'right'`: which side of the label starts at the (nudged) point. Also justifies multi-line labels | `'center'` | `hjust` |
| `'VerticalAlignment'` | `'bottom'`, `'middle'` or `'top'` | `'middle'` | `vjust` |
| `'Box'` | Draw a rounded box behind each label | `false` | `geom_label_repel` |
| `'BackgroundColor'` | Colour inside the boxes | `'w'` | `fill` |
| `'EdgeColor'` | Border of the boxes; `'auto'` = colour of the label | `'auto'` | |
| `'LabelPadding'` | Space between the text and the box border | `3` | `label.padding` |
| `'BoxPadding'` | Free space kept around each label | `2` | `box.padding` |
| `'PointPadding'` | Free space kept around each marker | `0` | `point.padding` |
| `'PointRadius'` | Marker radius, one value or one per point; `'auto'` reads it from the plot | `'auto'` | `point.size` |
| `'RepelPoints'` | `false` lets labels cover the points | `true` | `point.size = NA` |
| `'NudgeX'`, `'NudgeY'` | Shift the starting position of the labels, in data units | `0` | `nudge_x`, `nudge_y` |
| `'Direction'` | `'both'`, `'x'` (left/right only) or `'y'` (up/down only) | `'both'` | `direction` |
| `'XLim'`, `'YLim'` | Area where labels may go, in data units; `NaN` = no limit on that side | axes limits | `xlim`, `ylim` |
| `'MaxDistance'` | How far a label may move; `Inf` = anywhere in the axes | `100` | |
| `'Priority'` | One score per label; higher scores are placed first, closer to their points | input order | |
| `'ShowAll'` | Draw every label, even if it must overlap something | `false` | `max.overlaps = Inf` |
| `'MinSegmentLength'` | Draw a leader line only if it is longer than this; `0` = always, `Inf` = never | `6` | `min.segment.length` |
| `'SegmentColor'` | Colour of the leader lines; `'auto'` = colour of the label | `'auto'` | `segment.colour` |
| `'SegmentWidth'` | Width of the leader lines, in points | `0.5` | `segment.size` |

Any other text property (for example `'FontWeight','bold'` or `'FontName','Arial'`) is passed on to the labels. Type `help repelLabels` in MATLAB for the full description.

## How it works

ggrepel moves all the labels at once in a small physics simulation: labels repel each other and the points, and springs pull them back towards their points. `repelLabels` uses a simpler, deterministic method, so the same plot always gives the same result:

1. **Measure.** Each label is written once, invisibly, to measure its size in pixels.
2. **Map what is taken.** The plot area becomes a grid of pixels (an *occupancy grid*), and the pixels under the markers are marked as taken. A summed-area table gives the number of taken pixels inside any rectangle from only four values. Testing a candidate position therefore takes the same time however many points the plot has.
3. **Place one label at a time.** Each label tries positions at increasing distance from its point, shortest moves first, and takes the first free one. It avoids positions whose leader line would cross another label or another line, unless that would push it much further away. The label and its line are then marked as taken.
4. **One direction only.** With `'Direction','x'` or `'y'`, the labels first push each other apart along that direction (the 1-D version of ggrepel's repulsion). They keep the order of their points, so their lines do not cross.
5. **Draw.** Leader lines start at the edge of each marker, whose size is read from the plot, and end at the nearest edge of the label. Labels are stored in data units, so they stay on their points when you zoom.

Labels that find no free place within `'MaxDistance'` are left out, unless `'ShowAll'` is `true`.

## Limitations

- Works on 2-D Cartesian axes with numeric data and linear or logarithmic scales. It does not work on polar axes, geographic axes, or datetime and categorical axes.
- The layout is computed once. After changing the limits or the figure size, delete the labels and call `repelLabels` again:
  ```matlab
  [hText, hLine, hBox] = repelLabels(gca, x, y, labels);
  % ... change the plot ...
  h = [hText; hLine; hBox];
  delete(h(isgraphics(h)))          % delete only the objects that exist
  repelLabels(gca, x, y, labels);
  ```
- `repelLabels` sets the axes limits to manual, so that they do not change when the leader lines are added.
- Labels stay inside the axes (ggrepel can also place them outside the panel).
- Leader lines may pass over other data points, as in ggrepel.

## Requirements

- `repelLabels.m`: MATLAB R2017a or later, base MATLAB only (no toolbox).
- Examples: MATLAB R2019b or later (for `tiledlayout`).

## Citation

**Please cite ggrepel**, the package this work adapts:

> Slowikowski K. *ggrepel: Automatically Position Non-Overlapping Text Labels with 'ggplot2'*. R package version 0.9.8, 2026. https://doi.org/10.32614/CRAN.package.ggrepel

To cite this MATLAB adaptation:

> Cheynet E. (2026). *repelLabels: ggrepel-style text labels for MATLAB*. GitHub: https://github.com/ECheynet/repelLabels. MATLAB Central File Exchange: https://www.mathworks.com/matlabcentral/fileexchange/FILE-EXCHANGE-ID

## Related work

- [ggrepel](https://github.com/slowkow/ggrepel) (R), by Kamil Slowikowski: the original.
- [adjustText](https://github.com/Phlya/adjustText) (Python / Matplotlib), by Ilya Flyamer.

No ggrepel code is reused here: ggrepel is written in R and C++, and `repelLabels` uses a different placement method. This project is not affiliated with ggrepel or its authors.

The `mtcars` data come from Henderson H. V. and Velleman P. F. (1981), *Building multiple regression models interactively*, Biometrics 37, 391–411.

## License

BSD 3-Clause License, Copyright (c) 2026 Etienne Cheynet. See [LICENSE](LICENSE).

## Contributing

Bug reports, questions and suggestions are welcome: please open an [issue](https://github.com/ECheynet/repelLabels/issues).
