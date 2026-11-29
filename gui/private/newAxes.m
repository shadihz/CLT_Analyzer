function ax = newAxes(parent,tag,row,col)
% NEWAXES  uiaxes with a Tag, placed in a grid cell, title left-aligned and not larger than the labels (the axes toolbar
% does not hide it; the old GUI's tidyAxes).
% Module: gui (private)  |  used by: guiStepLayup, guiResultsLaminate
ax = uiaxes(parent,'Tag',tag); ax.Layout.Row = row; ax.Layout.Column = col;
try, ax.TitleHorizontalAlignment = 'left'; ax.TitleFontSizeMultiplier = 1; catch, end %#ok<NOCOMMA>
end
