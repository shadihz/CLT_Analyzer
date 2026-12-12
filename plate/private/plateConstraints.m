function [fixed,owner,mpc,warn] = plateConstraints(P,g)
% Module: plate (private)  |  used by: plateSolve
% constraint segments P.cons (x1 y1 x2 y2 dof row): points on mesh nodes fix DOF (owner = constraint index), points between nodes
% become multi-point constraints mpc (dofs, w shape weights, own constraint, d DOF; d = 0 for the internal rows of a rigid rail,
% railMpc); warn lists ignored parts
fixed = false(g.nd,1); owner = zeros(g.nd,1); warn = {};
mpc = struct('dofs',{{}},'w',{{}},'own',[],'d',[],'railC',[],'railK',{{}});   % railC / railK: rigid rail rows and their nodes (X98)
for c = 1:numel(P.cons)
    cs = P.cons(c); p1 = [cs.x1 cs.y1]; p2 = [cs.x2 cs.y2]; L = norm(p2-p1);
    if any(~isfinite([p1 p2])), warn{end+1} = sprintf('C%d has invalid coordinates.',cs.row); continue; end %#ok<AGROW>
    if isfield(cs,'rail') && ~isempty(cs.rail)               % rigid rail (X98): u, v flags belong to its pin, the nodes are slaved
        mpc = railMpc(c,cs,g,mpc); cs.dof(1:2) = false;
    end
    t = consParams(p1,p2,L,g);
    for s = 1:numel(t)
        [fixed,owner,mpc,w_] = consPoint(c,cs,p1 + t(s)*(p2-p1),L,g,fixed,owner,mpc);
        if ~isempty(w_), warn{end+1} = w_; end %#ok<AGROW>
    end
end
end
