function U0 = consOwnVal(cons,fixed,owner)
% Module: plate (private)  |  used by: prescribedU, prescribedClash
% value of the owning row per fixed DOF (0 where the row has no disp)
U0 = zeros(numel(fixed),1); k = find(fixed & owner > 0); d = mod(k - 1,5) + 1;
for i = 1:numel(k), v = cons(owner(k(i))).disp; if ~isempty(v), U0(k(i)) = v(d(i)); end, end
end
