function Res = plateEigQ(PQ)
% PLATEEIGQ  natural frequencies and linear buckling of a plate on a general mesh (roadmap X49): 4-node and 9-node quadrilaterals
%   (plateQuadMesh, plateHoleMesh, plateSkewMesh, plateNotchMesh, plateQuad9) and triangles (plateTriMesh, MITC3 or MITC3+).
%   Res = plateEigQ(PQ)   PQ as plateSolveQ (mesh, ABD, As, cons, stab, loads) plus
%     PQ.analysis = 'modal':  PQ.I = [I0 I1 I2] mass per area (plateInertia). Res.modal.f [Hz] (ascending, above 0.01 Hz), .W shapes
%                             per node (nn x modes, largest value 1: w, or |u,v| for an in-plane mode), .U mode vectors (all DOF),
%                             .type, .nrigid. No prestress.
%     PQ.analysis = 'buckle': the loads of PQ are the reference case (solved with plateSolveQ first). Res = that static result plus
%                             Res.buck.lambda (factors on the loads, ascending), .W, .N0ext. Prestress at the element centres.
%     PQ.nmodes (default 6).
%   Consistent mass (all five DOF, rotary inertia included) and geometric stiffness on w, integrated like the element stiffness. On a
%   rectangular 4-node mesh the results equal those of plateSolve. Not available with large deflection or nonlinear in-plane shear.
% Module: plate (public)  |  used by: validation
%   Steps (plate/private): quadConstraints, quadFrameT, quadStab, then quadModal or quadBuckle (quadMG, quadPoints).
refuseSecantQ(PQ);
m = PQ.mesh; nn = m.nn; nd = 5*nn; nm = 6; if isfield(PQ,'nmodes'), nm = PQ.nmodes; end
[K,~,edof] = plateQuadAssemble(PQ);
[~,fixed,st] = quadConstraints(PQ,m,nd,1e-6*max(m.a,m.b)); T = quadFrameT(st,nd); free = find(~fixed);
if ~isfield(PQ,'analysis') || ~any(strcmp(PQ.analysis,{'modal','buckle'}))
    error('plateEigQ:analysis','Give PQ.analysis = ''modal'' or ''buckle''.');
end
Kp = T'*K*T; Kf = Kp(free,free);
if ~strcmp(PQ.analysis,'modal'), Kf = quadStab(PQ,K,Kf,free,nn); end     % no springs in free vibration: they would be the lowest modes (as plateStab, M1)
Kf = (Kf + Kf')/2; nk = max(1,min(nm,numel(free) - 12));
if strcmp(PQ.analysis,'modal'), Res = quadModal(PQ,m,T,free,Kf,nk); else, Res = quadBuckle(PQ,m,T,free,Kf,nk,edof); end
end
