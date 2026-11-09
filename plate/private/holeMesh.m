function m = holeMesh(P,c)
% Module: plate (private)  |  used by: plateSolveHole
% mapped mesh around the hole (plateHoleMesh) or the V-notch (plateNotchMesh) of cut row c, P.map = [n1 n2 nr grade]
cx = c(2); cy = c(3); r = c(4); isNotch = c(1) == 3;
mp = P.map(:)'; if numel(mp) < 4, mp(4) = 0; end
if isNotch, m = plateNotchMesh(P.a,P.b,cx,cy,c(4),c(5),round(mp(1)),round(mp(2)),round(mp(3)),mp(4),c(6:end));   % V-notch: map = [flank root layers grade]
else, m = plateHoleMesh(P.a,P.b,cx,cy,r,round(mp(1)),round(mp(2)),round(mp(3)),mp(4)); end
end
