function [rows,ws] = v_BL(rows)
% BL. 9-node MITC9 plate element on the quadrilateral meshes (roadmap B5): transverse shear tied as in Bucalem and Bathe 1993 (Fig. 2),
% in-plane strains displacement-based (a flat plate has no membrane locking); Ochoa and Reddy 1992 Table 3.7-2; own Navier series
% (benchmarks/mitc9.source.txt)
a = 100; [X4,Q4] = blGrid(a,a,4,4); m4 = plateQuadMesh(X4,Q4); m9 = plateQuad9(m4);
rng(2); Xd = m4.X; inD = Xd(:,1) > 1e-9 & Xd(:,1) < a-1e-9 & Xd(:,2) > 1e-9 & Xd(:,2) < a-1e-9; Xd(inD,:) = Xd(inD,:) + 0.2*a/4*(2*rand(nnz(inD),2) - 1);
mD = plateQuad9(plateQuadMesh(Xd,Q4)); [ABDi,Asi] = blIso(1e4,0.3,1);
KD = plateQuadAssemble(struct('mesh',mD,'ABD',ABDi,'As',Asi)); bnd = any(abs([mD.X mD.X] - [0 0 a a]) < 1e-9,2); dI = reshape(5*(find(~bnd)-1)' + (1:5)',[],1); kq = 1e-3;
patchF = {@(x,y)[0 0 .5*kq*x^2 -kq*x 0],@(x,y)[0 0 kq*x*y -kq*y -kq*x],@(x,y)[1e-3*x 2e-4*y 0 0 0]}; patchN = {'constant curvature','constant twist','constant membrane strain'};
for k = 1:3
    U = zeros(5*mD.nn,1); for q = 1:mD.nn, U(5*(q-1) + (1:5)) = patchF{k}(mD.X(q,1),mD.X(q,2)); end
    Rr = KD*U; rows(end+1,:) = rec(sprintf('BL%d MITC9 patch test on a distorted mesh (straight edges): %s (interior residual / max force)',k,patchN{k}),0,max(abs(Rr(dI)))/max(abs(Rr)),1e-9,'roadmap B5'); %#ok<AGROW>
end
[ABDt,Ast] = blIso(1e4,0.3,a/1000); Dt = 1e4*(a/1000)^3/(12*(1 - 0.3^2)); q0 = 1e-9;
wt = blSolve(m9,ABDt,Ast,blSS(a,a,'Simply supported (hard)'),q0); wK = 0.00406235*q0*a^4/Dt;          % Kirchhoff, square, simply supported
rows(end+1,:) = rec('BL4 thin isotropic square plate (a/h = 1000), simply supported, uniform load, 4 x 4 MITC9: centre deflection against the Kirchhoff value 0.00406235 q a^4 / D (no shear locking; relative error)',0,abs(wt/wK - 1),0.005,'roadmap B5');
eB = zeros(1,2); pB = 1e-3; nB = [2 10]; refB = [1.950 0.958];
for k = 1:2
    [ABD,As,h] = blCross(nB(k),a); wf = @(n) blSolve(plateQuad9(plateQuadMesh(blGridX(a,n),blGridQ(n))),ABD,As,blSS1(a),pB)/(pB*a^4)*100*h^3;   % w E2 h^3 100 / (p a^4), E2 = 1
    w4 = wf(4); w8 = wf(8); wN = blNavier(ABD,As,a,pB,99)/(pB*a^4)*100*h^3;
    eB(k) = max(abs(w4/refB(k) - 1)/0.01, abs(w8/wN - 1)/0.001);
end
rows(end+1,:) = rec('BL5 Ochoa and Reddy Table 3.7-2: antisymmetric cross-ply (N = 2, 10), uniform load, a/h = 10, SS1: 4 x 4 MITC9 within 1 % of the book (1.950, 0.958; 2 x 2 nine-node quarter plate) and 8 x 8 within 0.1 % of the Navier series (largest error / tolerance)',0,max(eB),1,'roadmap B5: tolerances fixed before the run');
w4q = blSolve(plateQuadMesh(blGridX(a,8),blGridQ(8)),ABDt,Ast,blSS(a,a,'Simply supported (hard)'),q0);   % equal node count (9 x 9): quad4 8 x 8 vs quad9 4 x 4
rows(end+1,:) = rec('BL6 equal node count (9 x 9 nodes): 4 x 4 MITC9 is more accurate than 8 x 8 MITC4 on the thin plate (error ratio MITC9 / MITC4)',0,abs(wt/wK - 1)/abs(w4q/wK - 1),0.5,'roadmap B5');
consM = struct('x1',{0,0},'y1',{0,0},'x2',{0,a},'y2',{a,0},'dof',{logical([1 0 1 1 1]),logical([0 1 0 0 0])},'row',{1,2});
Rm = plateSolveQ(struct('mesh',mD,'ABD',ABDi,'As',Asi,'cons',consM,'lines',[2 0 0 5 0 0],'stab',false)); Um = Rm.U(Rm.edof);
exM = ABDi(1:3,1:3)\[5;0;0]; e6c = zeros(mD.E,3); for e = 1:mD.E, s6 = plateQ9Strain(mD,e,Um(e,:)'); e6c(e,:) = s6(1:3); end
rows(end+1,:) = rec('BL7 uniform edge tension on the distorted MITC9 mesh (consistent quadratic edge loads): uniform membrane strain in every element and equilibrium (max relative error)',0, ...
    max(max(abs(e6c - exM'),[],'all')/max(abs(exM)), abs(Rm.sumLoad(1) + Rm.sumReact(1))/abs(Rm.sumLoad(1))),1e-9,'roadmap B5');
okN = false; try, RN = plateSolveQ(struct('mesh',m9,'ABD',ABDt,'As',Ast,'cons',blSS(a,a,'Simply supported (hard)'),'press',[q0 0 0 a a],'stab',true,'nlin',struct('on',true))); okN = isfield(RN,'nl'); catch, end
rows(end+1,:) = rec('BL8 large deflection on a 9-node mesh solves (first: refused with a message; roadmap X50 lifted the refusal, checks in group BT) (1 = solved)',1,double(okN),0,'roadmap B5, X50');
ws = struct();
end
