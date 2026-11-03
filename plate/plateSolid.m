function Sd = plateSolid(Res,R,opt)
% PLATESOLID  the plate result as a solid with its real thickness and one layer per ply (roadmap C2).
%   Sd = plateSolid(Res,R,opt)  Res plate result, R = cltAnalyze result (ply interfaces R.z).  opt (all optional): exag thickness factor (1),
%   scale displacement factor (0 = undeformed), cut [axis value]: keep the elements whose centre has x (axis 1) or y (axis 2) <= value ([]).
%   A point at depth z moves by scale*(u + z*beta_x, v + z*beta_y, w) (first-order shear theory); depths are drawn exag times larger.
%   Sd.V vertices (node j at interface i is row j + (i-1)*numel(Res.X)), Sd.F quadrilateral faces, Sd.ply ply of each face, Sd.wall true for walls,
%   Sd.node mesh node of each vertex, Sd.z true depth of each vertex.  Faces: top and bottom surfaces, and one wall per ply along every free edge
%   (outline, hole edges and the cut), so the layers show without drawing the inside.
% Module: plate (public)  |  used by: <GUI>, validation
if nargin < 3, opt = struct(); end
if ~isfield(opt,'exag'), opt.exag = 1; end
if ~isfield(opt,'scale'), opt.scale = 0; end
if ~isfield(opt,'cut'), opt.cut = []; end
N = numel(Res.X); n = numel(R.z) - 1; s = opt.scale;
act = true(size(Res.nodes,1),1); if isfield(Res,'active'), act = logical(Res.active(:)); end
if ~isempty(opt.cut)
    xy = {Res.X(:),Res.Y(:)}; c = xy{opt.cut(1)}; act = act & mean(c(Res.nodes),2) <= opt.cut(2);
end
Rk = Res; Rk.active = act; Eb = plateBoundary(Rk); nd = Res.nodes(act,:);
z = repelem(R.z(:),N); j = repmat((1:N)',n + 1,1);
Sd.V = [Res.X(j) + s*(Res.u(j) + z.*Res.bx(j)), Res.Y(j) + s*(Res.v(j) + z.*Res.by(j)), opt.exag*z + s*Res.w(j)];
Sd.node = j; Sd.z = z;
Fw = zeros(n*size(Eb,1),4); pw = zeros(size(Fw,1),1);
for k = 1:n
    r = (k - 1)*size(Eb,1) + (1:size(Eb,1)); Fw(r,:) = [Eb + (k - 1)*N, Eb(:,[2 1]) + k*N]; pw(r) = k;
end
Sd.F = [nd + n*N; nd; Fw]; Sd.ply = [n*ones(size(nd,1),1); ones(size(nd,1),1); pw];
Sd.wall = [false(2*size(nd,1),1); true(size(Fw,1),1)];
end
