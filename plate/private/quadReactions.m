function rea = quadReactions(Rp,owner,st,nc)
% Module: plate (private)  |  used by: plateSolveQ
% reactions per constraint [Rx Ry Rz Mbx Mby] in global components from the residual Rp in the edge frames (st of quadConstraints);
% at a corner of two rows that hold one direction each, the node's pair is split along those directions (cornerSplit, X88)
frame = st.frame; rea = zeros(nc,5); sp = st.split; ds = 5*(sp(:,1) - 1) + 3*(sp(:,2) - 1) + [1 2]; owner(ds(:)) = 0;
for dd = find(owner > 0)'
    c = owner(dd); k = mod(dd - 1,5) + 1; n = ceil(dd/5);
    if k == 3, rea(c,3) = rea(c,3) + Rp(dd);
    elseif k <= 2, ph = frame(n,1); rea(c,1:2) = rea(c,1:2) + Rp(dd)*[cos(ph) sin(ph)]*(k == 1) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 2);
    else, ph = frame(n,2); rea(c,4:5) = rea(c,4:5) + Rp(dd)*[cos(ph) sin(ph)]*(k == 4) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 5);
    end
end
rea = cornerSplit(rea,Rp,sp);
end
