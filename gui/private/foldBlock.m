function foldBlock(fig,blockTag,linkTag)
% FOLDBLOCK  fold or unfold a block (its grid row: 0 <-> 'fit'); the link-style button shows the state (triangle right / down).
% Module: gui (private)  |  used by: guiStepLoads, guiStepAnalysis
b = findall(fig,'Tag',blockTag); g = b.Parent; r = b.Layout.Row; lk = findall(fig,'Tag',linkTag);
open = isequal(g.RowHeight{r},0);
g.RowHeight{r} = ternary(open,'fit',0);
lk.Text = [char(ternary(open,9662,9656)) lk.Text(2:end)];
end
