function p = plateActLoad(p,act,selP,selQ)
% PLATEACTLOAD  load tables after a loads button: add a point load (centre, Fz = 100 N), a pressure patch, an edge line load (right
% edge, qx = 10 N/mm), or delete the selected rows (old GUI addPointLoad, addPatchLoad, addEdgeLoad, delRows).
% Module: gui (private)  |  used by: plateAction
T = plateTypes();
switch act
    case 'addPoint',    p.pointLoads(end+1,:) = {p.a/2,p.b/2,0,0,100,0,0};
    case 'addPatch',    p.distLoads(end+1,:) = {true,T.qtypes{1},'Left',p.a/3,p.b/3,2*p.a/3,2*p.b/3,0,0,0.002};
    case 'addEdgeLoad', p.distLoads(end+1,:) = {true,T.qtypes{3},'Right',0,0,0,0,10,0,0};
    case 'delPoint'
        if isempty(selP), error('Select a load row first.'); end
        p.pointLoads(selP,:) = [];
    otherwise
        if isempty(selQ), error('Select a distributed-load row first.'); end
        p.distLoads(selQ,:) = [];
end
end
