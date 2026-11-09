function sg = sgEmpty()
% Module: plate (private)  |  used by: plateSingularities, sgHoles, sgNotches, sgCorners, sgPointLoads, sgPointSupports
% empty list of mesh-dependent locations (fields type, x, y, r, dev, note)
sg = struct('type',{},'x',{},'y',{},'r',{},'dev',{},'note',{});
end
