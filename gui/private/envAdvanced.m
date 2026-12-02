function envAdvanced(fig)
% ENVADVANCED  fold or unfold the Advanced block of step 2 (its grid row: 0 <-> 'fit'); the link shows the state.
% Module: gui (private)  |  used by: guiStepLoads
b = findall(fig,'Tag','v3EnvAdvBlock'); g = b.Parent; r = b.Layout.Row; lk = findall(fig,'Tag','v3EnvAdvanced');
open = isequal(g.RowHeight{r},0);
g.RowHeight{r} = ternary(open,'fit',0);
lk.Text = [char(ternary(open,9662,9656)) lk.Text(2:end)];
end
