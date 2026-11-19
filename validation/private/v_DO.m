function [rows,ws] = v_DO(rows)
% DO. one-element meshes (roadmap X78): U(edof) with a 1 x 20 / 1 x 45 index into the column U returned a column, so every path that
%   reads element displacements failed on a 1 x 1 mesh (structured grid, 4-node and nine-node quadrilaterals). Fixed once in
%   plate/private/edofU. Tolerances fixed before the fix.
z6 = zeros(6,1); m = matNames(); M = libraryMaterial({m.T300}); H = defaultEnv(); H.on = false;
L = makeLaminate(M,1,[0 90 90 0],0.25); R = cltAnalyze(M,L,z6,0,H); nl = struct('on',true,'steps',2,'tol',1e-10,'maxit',30);
P = ssPlateInput(R,L,100,100,1,1); P.press = [1e-6 0 0 100 100];
Q = P; Q.corners = [0 0; 100 0; 100 100; 0 100]; Q.map = [1 1]; Q.order = 9; Q4 = rmfield(Q,'order');
u0 = struct('x1',0,'y1',0,'x2',0,'y2',100,'dof',logical([1 0 0 0 0]),'row',5);   % buckling: left edge held in-plane, right edge compressed
Pb = P; Pb.cons(end+1) = u0; Pb.lines = [2 0 0 -1 0 0]; Pb.analysis = 'buckle'; Qb = Q; Qb.cons = Pb.cons; Qb.lines = Pb.lines; Qb.analysis = 'buckle';
Q4b = Q4; Q4b.cons = Pb.cons; Q4b.lines = Pb.lines; Q4b.analysis = 'buckle';
Pn = P; Pn.nlin = nl; Qn = Q; Qn.nlin = nl; Q4n = Q4; Q4n.nlin = nl;
t = {@() plateSolve(Pn), @() plateSolve(Pb), @() plateErrorIndicator(P,plateSolve(P)), @() plateSolveSkew(Qn), @() plateSolveSkew(Q4n), ...
     @() plateSolveSkew(Qb), @() plateSolveSkew(Q4b), @() plateErrorQ(Q,plateSolveSkew(Q))};
bad = 0; for k = 1:numel(t), try, t{k}(); catch, bad = bad + 1; end, end
dw = NaN; bf = NaN;   % values on the nine-node mesh only: the 1 x 1 grid and 4-node meshes have no free deflection (corner nodes held)
try
    dw = max(abs(plateSolveSkew(Qn).w))/max(abs(plateSolveSkew(Q).w)) - 1; bf = plateSolveSkew(Qb).buck.lambda(1);
catch
end
rows(end+1,:) = rec('DO1 1 x 1 meshes (structured grid, 4-node and nine-node quadrilaterals): large deflection, buckling and the error indicators run; nine-node: at a tiny load the large-deflection centre deflection equals the linear one within 1e-6, the buckling factor is positive (count of violations)', ...
    0,bad + nnz(~(abs(dw) < 1e-6)) + nnz(~(bf > 0)),0,sprintf('failing paths %d of %d; w ratio - 1 %s; buckling factors %s',bad,numel(t),mat2str(dw,3),mat2str(bf,4)));
ws = struct();
end
