function prescribedClash(consFn,cons,mv)
% Module: plate (private)  |  used by: prescribedU
% refuses two moving rows mv (rows with a nonzero prescribed displacement) that hold one DOF at different nonzero values (roadmap X99:
% two rigid edges cannot hold one node at two places); consFn(cs) = [fixed, owner] of the rows cs
for i = 1:numel(mv)
    [f1,o1] = consFixOwn(consFn,cons(mv(i))); v1 = consOwnVal(cons(mv(i)),f1,o1);
    for j = i + 1:numel(mv)
        [f2,o2] = consFixOwn(consFn,cons(mv(j))); v2 = consOwnVal(cons(mv(j)),f2,o2);
        if any(v1 ~= 0 & v2 ~= 0 & abs(v1 - v2) > 1e-12)
            error('plateSolve:prescribedConflict','Supports C%d and C%d move a shared node to different prescribed displacements: two rigid edges cannot hold one node at two places. Give them the same value there or end one segment before the shared node.',cons(mv(i)).row,cons(mv(j)).row);
        end
    end
end
end
