function q = plateQuery(Res,Rec,x,y)
% PLATEQUERY  everything at a point of a plate result (roadmap C5): the nearest node and the element that holds the point.
%   q = plateQuery(Res,Rec,x,y)  Res plate result, Rec = plateRecover result.
%   q.node node number (0: none), q.xn, q.yn, q.u, q.v, q.w, q.bx, q.by;  q.elem element number (0: hole, cutout or outside, same rule
%   as the probe), q.xc, q.yc, q.Nx .. q.Mxy, q.FImax, q.crit (critical ply), q.SRmin, q.delMax, q.FIply (per ply), q.sgx, q.sgy, q.stxy,
%   q.sg1, q.sg2, q.st12 (ply surfaces: column 2k-1 bottom, 2k top of ply k).
% Module: plate (public)  |  used by: <GUI>, validation
act = true(size(Res.nodes,1),1); if isfield(Res,'active'), act = logical(Res.active(:)); end
used = unique(Res.nodes(act,:)); [~,i] = min(hypot(Res.X(used) - x,Res.Y(used) - y)); q.node = 0;
if ~isempty(i)
    j = used(i); q.node = j; q.xn = Res.X(j); q.yn = Res.Y(j);
    f = {'u','v','w','bx','by'}; for k = 1:5, q.(f{k}) = Res.(f{k})(j); end
end
E = size(Res.nodes,1);
if isfield(Res,'quad') && Res.quad, o = plateProbeQ(Res,(1:E)','elem',[x y]); else, o = plateProbe(Res,(1:E)','elem',[x y]); end
q.elem = 0; if isfinite(o.v), q.elem = o.v; end
if q.elem == 0, return; end
e = q.elem; q.xc = Rec.xc(e); q.yc = Rec.yc(e);
f = {'Nx','Ny','Nxy','Mx','My','Mxy','FImax','crit','SRmin','delMax'}; for k = 1:numel(f), q.(f{k}) = Rec.(f{k})(e); end
f = {'FIply','sgx','sgy','stxy','sg1','sg2','st12'}; for k = 1:numel(f), q.(f{k}) = Rec.(f{k})(e,:); end
end
