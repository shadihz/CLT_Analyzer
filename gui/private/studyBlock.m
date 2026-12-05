function b = studyBlock(g,tag,pairs)
% STUDYBLOCK  an input block of Analysis > Studies (Tag; shown or hidden by studyView): a grid of label / control pairs.
% Module: gui (private)  |  used by: guiStudies
b = uigridlayout(g,[1 2*pairs],'Tag',tag); b.ColumnWidth = repmat({'fit','1x'},1,pairs); b.Padding = [0 0 0 0];
if pairs == 1, b.ColumnWidth = {'1x'}; end
end
