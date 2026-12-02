function dcu = plateEditCut(p,ev)
% PLATEEDITCUT  a cutout whose shape becomes a V-notch on an edge is placed on that edge: the same depth when it already was a
% notch, otherwise a default one (old GUI onEditCut).
% Module: gui (private)  |  used by: plateTableEdit
dcu = p.cutouts;
if ev.Indices(2) ~= 2 || ~startsWith(ev.NewData,'V-notch') || notchEdge(ev.NewData) <= 0, return; end
r = ev.Indices(1); A = p.a; B = p.b; ed = notchEdge(ev.NewData); depth = 0.2*A;
if startsWith(ev.PreviousData,'V-notch')
    dE = [dcu{r,4} A - dcu{r,3} B - dcu{r,4} dcu{r,3}]; oldEd = notchEdge(ev.PreviousData);
    if oldEd <= 0, depth = min(dE); else, depth = dE(oldEd); end   % 0 nearest edge, < 0 outline edge (X60)
else
    dcu{r,5} = 60; dcu{r,6} = 0.01*A;
end
depth = min(depth,0.8*[B A B A]*(1:4 == ed)');           % stays inside the plate along the new direction
roots = [A/2 depth; A - depth B/2; A/2 B - depth; depth B/2];
dcu{r,3} = roots(ed,1); dcu{r,4} = roots(ed,2);
end
