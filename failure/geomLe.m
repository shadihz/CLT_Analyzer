function le = geomLe(x,y,a,b,thdeg)
% Module: failure (public)  |  used by: plateRecover
% embedded fibre length: distance from (x,y) along the fibre to the nearest plate edge (cut fibre end)
c = cosd(thdeg); s = sind(thdeg); le = inf(size(x));
for sg = [1 -1]
    cc = sg*c; ss = sg*s; tx = inf(size(x)); ty = tx;
    if cc > 1e-12, tx = (a-x)/cc; elseif cc < -1e-12, tx = (0-x)/cc; end
    if ss > 1e-12, ty = (b-y)/ss; elseif ss < -1e-12, ty = (0-y)/ss; end
    le = min(le,min(tx,ty));
end
le = max(le,1e-6);
end
