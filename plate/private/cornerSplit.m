function rea = cornerSplit(rea,Rp,sp)
% Module: plate (private)  |  used by: quadReactions
% roadmap X88: at a corner node where two rows hold one in-plane direction (or rotation) each, the node's reaction pair R (global axes)
% is split along the held directions d1, d2: R = a1 d1 + a2 d2, a1 d1 to the first row, a2 d2 to the second (independent of how the
% plate lies in its plane; axis-parallel corners give the global components as before). sp rows [node pair row1 angle1 row2 angle2]
for k = 1:size(sp,1)
    i = 5*(sp(k,1) - 1) + 3*(sp(k,2) - 1) + (1:2); cols = 3*(sp(k,2) - 1) + (1:2);
    D = [cos(sp(k,[4 6])); sin(sp(k,[4 6]))]; D(abs(D) < 1e-14) = 0; a = D\Rp(i);   % exact zeros: axis-parallel corners bit-identical
    rea(sp(k,3),cols) = rea(sp(k,3),cols) + a(1)*D(:,1)'; rea(sp(k,5),cols) = rea(sp(k,5),cols) + a(2)*D(:,2)';
end
end
