function Sd = plateSolid(Res,R,opt)
% PLATESOLID  the plate result as a solid with its real thickness and one layer per ply (roadmap C2).
%   Sd = plateSolid(Res,R,opt)  Res plate result, R = cltAnalyze result (ply interfaces R.z).  opt (all optional): exag thickness factor (1),
%   scale displacement factor (0 = undeformed), cut [axis value]: keep the elements whose centre has x (axis 1) or y (axis 2) <= value ([]).
%   zDraw: drawn depth of every ply interface (numel(R.z) values), replaces exag*R.z; used to draw a sandwich core thinner than it is.
%   A point at depth z moves by scale*(u + z*beta_x, v + z*beta_y, w) (first-order shear theory; a refined zigzag result adds phi(z) psi); depths are drawn exag times larger.
%   Every ply has its own bottom and top corners, so a stress jump between plies shows: node j at the bottom of ply k is vertex j + (2k-2)*N,
%   at its top j + (2k-1)*N (N = numel(Res.X)).  Sd.V vertices, Sd.F quadrilateral faces (top faces first, then bottom faces, then walls),
%   Sd.ply ply of each face, Sd.wall true for walls, Sd.node mesh node, Sd.z true depth and Sd.plyV ply of each vertex.
%   Walls: one per ply along every free edge (outline, hole edges and the cut), so the layers show without drawing the inside.
% Module: plate (public)  |  used by: <GUI>, validation
if nargin < 3, opt = struct(); end
if ~isfield(opt,'exag'), opt.exag = 1; end
if ~isfield(opt,'scale'), opt.scale = 0; end
if ~isfield(opt,'cut'), opt.cut = []; end
if ~isfield(opt,'zDraw'), opt.zDraw = opt.exag*R.z(:); end
N = numel(Res.X); n = numel(R.z) - 1; s = opt.scale;
act = true(size(Res.nodes,1),1); if isfield(Res,'active'), act = logical(Res.active(:)); end
if ~isempty(opt.cut)
    xy = {Res.X(:),Res.Y(:)}; c = xy{opt.cut(1)}; act = act & mean(c(Res.nodes),2) <= opt.cut(2);
end
Rk = Res; Rk.active = act; Eb = plateBoundary(Rk); nd = Res.nodes(act,:);
zl = reshape([R.z(1:n)'; R.z(2:n+1)'],[],1); z = repelem(zl,N); zd = opt.zDraw(:); zd = repelem(reshape([zd(1:n)'; zd(2:n+1)'],[],1),N); j = repmat((1:N)',2*n,1);
Sd.V = [Res.X(j) + s*(Res.u(j) + z.*Res.bx(j)), Res.Y(j) + s*(Res.v(j) + z.*Res.by(j)), zd + s*Res.w(j)];
if isfield(Res,'psx')                                      % refined zigzag result (roadmap D5): + phi(z) psi, the kink at every interface
    Zf = Res.rzt.Z.phi; fz = @(c) repelem(reshape([Zf(1:n,c)'; Zf(2:n+1,c)'],[],1),N);
    Sd.V(:,1:2) = Sd.V(:,1:2) + s*[fz(1).*Res.psx(j) fz(2).*Res.psy(j)];
end
Sd.node = j; Sd.z = z; Sd.plyV = repelem(ceil((1:2*n)'/2),N);
Fw = zeros(n*size(Eb,1),4); pw = zeros(size(Fw,1),1);
for k = 1:n
    r = (k - 1)*size(Eb,1) + (1:size(Eb,1)); Fw(r,:) = [Eb + (2*k - 2)*N, Eb(:,[2 1]) + (2*k - 1)*N]; pw(r) = k;
end
Sd.F = [nd + (2*n - 1)*N; nd; Fw]; Sd.ply = [n*ones(size(nd,1),1); ones(size(nd,1),1); pw];
Sd.wall = [false(2*size(nd,1),1); true(size(Fw,1),1)];
end
