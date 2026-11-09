function rea = quadReactions(Rp,owner,frame,nc)
% Module: plate (private)  |  used by: plateSolveQ
% reactions per constraint [Rx Ry Rz Mbx Mby] in global components from the residual Rp in the edge frames
rea = zeros(nc,5);
for dd = find(owner > 0)'
    c = owner(dd); k = mod(dd - 1,5) + 1; n = ceil(dd/5);
    if k == 3, rea(c,3) = rea(c,3) + Rp(dd);
    elseif k <= 2, ph = frame(n,1); rea(c,1:2) = rea(c,1:2) + Rp(dd)*[cos(ph) sin(ph)]*(k == 1) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 2);
    else, ph = frame(n,2); rea(c,4:5) = rea(c,4:5) + Rp(dd)*[cos(ph) sin(ph)]*(k == 4) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 5);
    end
end
end
