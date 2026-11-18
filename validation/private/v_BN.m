function [rows,ws] = v_BN(rows)
% BN. nodal smoothing by superconvergent patch recovery and the error estimate from it on general meshes (roadmap X52): plateSPR,
% plateErrorQ; Zienkiewicz and Zhu 1992 (benchmarks/spr.source.txt). Tolerances fixed before the first run.
a = 100; sq = [0 0; a 0; a a; 0 a]; L = 200; rH = 25; nH = ceil(2*pi*rH/8); tH = 2*pi*(0:nH-1)'/nH;
mT = plateTriMesh([0 0; L 0; L L; 0 L],{L/2 + rH*[cos(tH) sin(tH)]},8); mS = plateSkewMesh([0 0; 300 0; 360 200; 0 200],linspace(0,1,9),linspace(0,1,7)); m9 = plateQuad9(mS);
fl = @(x,y) [2 + 0.03*x - 0.05*y, -1 + 0.01*x + 0.02*y]; eL = 0; th6 = (0:5)'*pi/3; mY = plateQuadMesh([0 0; 10*cos(th6) 10*sin(th6)],[1 2 3 4; 1 4 5 6; 1 6 7 2]);   % three elements at one node
for mm = {mT,mS,m9,mY}
    m = mm{1}; N = plateSPR(m,fl(m.xc,m.yc)); eL = max(eL,max(abs(N - fl(m.X(:,1),m.X(:,2))),[],'all'));
end
rows(end+1,:) = rec('BN1 patch recovery reproduces a linear field at every node, boundary and mid-side nodes included: triangle mesh with a hole (it has corner triangles outside every patch), skewed 4-node mesh, 9-node mesh, three quadrilaterals around one node (max error)',0,eL,1e-9,'Zienkiewicz, Zhu 1992, Sections 2.1, 2.3');
fq = @(x,y) 1e-3*(x.^2 + 0.5*x.*y - 0.7*y.^2); eQ = zeros(1,2); nq = [8 16];
for k = 1:2
    [Xg,Qg] = blGrid(a,a,nq(k),nq(k)); mq = plateQuadMesh(Xg,Qg); N = plateSPR(mq,fq(mq.xc,mq.yc)); in = all(mq.X > 1e-9 & mq.X < a - 1e-9,2); eQ(k) = max(abs(N(in) - fq(mq.X(in,1),mq.X(in,2))));
end
rows(end+1,:) = rec('BN2 quadratic field on a uniform 4-node mesh: the error of the recovered interior nodal values falls with the square of the element size (ratio from 8 x 8 to 16 x 16)',4,eQ(1)/eQ(2),0.05,sprintf('errors %.3g and %.3g',eQ(1),eQ(2)));
% thin simply supported plate under uniform load: recovered moment at the centre, effectivity of the error estimate against the Navier series
E = 1e4; nu = 0.3; h = 1; q0 = 1e-3; [ABD,As] = blIso(E,nu,h); D = E*h^3/(12*(1 - nu^2)); Db = ABD(4:6,4:6); cons = blSS(a,a,'Simply supported (hard)');
[kx,ky,kxy] = blNavierKappa(a,q0,D,61); kex = @(x,y) [kx(x,y) ky(x,y) kxy(x,y)]; [qxN,qyN] = blNavierQ(a,q0,D,61); dq = cell(1,4); Mex = 0.0479*q0*a^2; res = zeros(4,3); nm = {'4-node 8 x 8','4-node 16 x 16','triangles a/8','triangles a/16'};
[X8,Q8] = blGrid(a,a,8,8); [X16,Q16] = blGrid(a,a,16,16); ms = {plateQuadMesh(X8,Q8),plateQuadMesh(X16,Q16),plateTriMesh(sq,{},a/8,[a/2 a/2]),plateTriMesh(sq,{},a/16,[a/2 a/2])};
for k = 1:4
    PQ = struct('mesh',ms{k},'ABD',ABD,'As',As,'cons',cons,'press',[q0 0 0 a a]); R = plateSolveQ(PQ); [eta,etaG,S] = plateErrorQ(PQ,R);
    [~,ic] = min(hypot(ms{k}.X(:,1) - a/2,ms{k}.X(:,2) - a/2)); Ck = ms{k}.quads; if k > 2, Ck = ms{k}.elems; end, tr = 0;
    ne = size(Ck,2); W = toeplitz([4 2 1 2])/36; if ne == 3, W = (ones(3) + eye(3))/12; end; dk = cell(1,ne);   % true error at the element nodes, integrated as the estimate (X53)
    for i = 1:ne, xk = ms{k}.X(Ck(:,i),:); dk{i} = S.e6(:,4:6) - kex(xk(:,1),xk(:,2)); dq{i} = S.r(:,7:8) - [qxN(xk(:,1),xk(:,2)) qyN(xk(:,1),xk(:,2))]; end   % shear too (X61)
    for i = 1:ne, for j = 1:ne, tr = tr + W(i,j)*sum(ms{k}.area.*(sum((dk{i}*Db).*dk{j},2) + sum((dq{i}/As).*dq{j},2))); end, end
    res(k,:) = [abs(S.rN(ic,4))/Mex - 1, sqrt(sum(eta.^2))/sqrt(tr), etaG];
end
rows(end+1,:) = rec('BN3 thin simply supported plate, uniform load: recovered bending moment at the centre node within 2 % of 0.0479 q a^2 on the 16 x 16 four-node mesh and on the triangle mesh a/16 (max relative error)',0,max(abs(res([2 4],1))),0.02, ...
    sprintf('%s: %.2f %%; %s: %.2f %%; coarser meshes %.2f and %.2f %%',nm{2},100*res(2,1),nm{4},100*res(4,1),100*res(1,1),100*res(3,1)));
rows(end+1,:) = rec('BN4 effectivity of the error estimate (estimated / true error in the energy norm, true = the centre value of the element against the Navier series at its nodes; first written against the series at the element centres, which are the superconvergent points and give no measure of the element error) between 0.7 and 1.3 on all four meshes (largest deviation from 1 / 0.3)',0,max(abs(res(:,2) - 1))/0.3,1, ...
    sprintf('effectivity %s (4-node 8, 16; triangles a/8, a/16)',mat2str(round(res(:,2)',2))));
rows(end+1,:) = rec('BN5 the global relative error falls about in proportion to the element size: ratio from 8 x 8 to 16 x 16 on the 4-node mesh between 1.7 and 2.3, and it falls on the triangles (ratio above 1.5) (1 = both)',1, ...
    double(res(1,3)/res(2,3) > 1.7 && res(1,3)/res(2,3) < 2.3 && res(3,3)/res(4,3) > 1.5),0,sprintf('global relative error %s',mat2str(round(res(:,3)',4))));
PH = struct('mesh',mT,'ABD',ABD,'As',As,'cons',blSS(L,L,'Simply supported (hard)'),'press',[q0 0 0 L L]); RH = plateSolveQ(PH); [etH,egH,SH] = plateErrorQ(PH,RH);
m1 = plateQuadMesh([0 0; 10 0; 10 10; 0 10],[1 2 3 4]); N1 = plateSPR(m1,[3 5]);
okB = false; try, plateSPR(mT,ones(mT.E + 1,1)); catch ME, okB = strcmp(ME.identifier,'plateSPR:size'); end
rows(end+1,:) = rec('BN6 plate with a hole on triangles: finite element and nodal results at every element and node, global error between 0 and 1; a mesh of one element (no interior patch) returns the element value at its nodes; a wrong number of values is refused (1 = all)',1, ...
    double(all(isfinite(etH)) && all(isfinite(SH.rN),'all') && egH > 0 && egH < 1 && numel(etH) == mT.E && max(abs(N1 - [3 5]),[],'all') < 1e-12 && okB),0,sprintf('global relative error of the holed plate %.3f',egH));
ws = struct();
end
