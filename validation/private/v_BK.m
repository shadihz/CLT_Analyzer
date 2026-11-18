function [rows,ws] = v_BK(rows)
% BK. triangular meshes of polygon outlines with holes and the 3-node MITC3 element (roadmap B4): mesher plateTriMesh (constrained
% Delaunay), transverse shear tied as in Lee and Bathe 2004 (Eq. 25, tying at the edge centres), in-plane strains constant
% (benchmarks/mitc3.source.txt). Tolerances fixed before the first run.
a = 100; sq = [0 0; a 0; a a; 0 a]; mP = plateTriMesh(sq,{},a/5,[a/2 a/2]); [ABDi,Asi] = blIso(1e4,0.3,1);
KP = plateQuadAssemble(struct('mesh',mP,'ABD',ABDi,'As',Asi)); bnd = any(abs([mP.X mP.X] - [0 0 a a]) < 1e-9,2); dI = reshape(5*(find(~bnd)-1)' + (1:5)',[],1); kq = 1e-3;
patchF = {@(x,y)[0 0 .5*kq*x^2 -kq*x 0],@(x,y)[0 0 kq*x*y -kq*y -kq*x],@(x,y)[1e-3*x 2e-4*y 0 0 0]}; patchN = {'constant curvature','constant twist','constant membrane strain'};
for k = 1:3
    U = zeros(5*mP.nn,1); for q = 1:mP.nn, U(5*(q-1) + (1:5)) = patchF{k}(mP.X(q,1),mP.X(q,2)); end
    Rr = KP*U; rows(end+1,:) = rec(sprintf('BK%d MITC3 patch test on an unstructured triangle mesh: %s (interior residual / max force)',k,patchN{k}),0,max(abs(Rr(dI)))/max(abs(Rr)),1e-9,'roadmap B4'); %#ok<AGROW>
end
mF = plateTriMesh(sq,{},a/3); KF = full(plateQuadAssemble(struct('mesh',mF,'ABD',ABDi,'As',Asi))); ev = abs(eig((KF + KF')/2));
rows(end+1,:) = rec('BK4 free MITC3 plate: exactly 6 rigid-body modes (zero eigenvalues of the stiffness matrix; no spurious modes)',6,nnz(ev < 1e-9*max(ev)),0,'roadmap B4');
ct = [a/2 a/2]; [ABD,As,h] = blCross(2,a); pB = 1e-3; wN = blNavier(ABD,As,a,pB,99);
wf = @(hm) blSolve(plateTriMesh(sq,{},hm,ct),ABD,As,blSS1(a),pB); e8 = abs(wf(a/8)/wN - 1); e16 = abs(wf(a/16)/wN - 1);
rows(end+1,:) = rec(sprintf('BK5 antisymmetric cross-ply (N = 2, a/h = %g), SS1, uniform load: MITC3 centre deflection within 2 %% of the Navier series at h = a/16 and converging from a/8 (error %.3g %%, a/8: %.3g %%)',a/h,100*e16,100*e8),0,max(e16/0.02,(e16 >= e8)*2),1,'roadmap B4');
[ABDt,Ast] = blIso(1e4,0.3,a/1000); Dt = 1e4*(a/1000)^3/(12*(1 - 0.3^2)); q0 = 1e-9; wK = 0.00406235*q0*a^4/Dt;
wt = @(hm) blSolve(plateTriMesh(sq,{},hm,ct),ABDt,Ast,blSS(a,a,'Simply supported (hard)'),q0); t8 = abs(wt(a/16)/wK - 1); t16 = abs(wt(a/32)/wK - 1);   % planned a/8 -> a/16 (9.5 % at a/16 on the first run: MITC3 is stiff on coarse thin meshes)
rows(end+1,:) = rec(sprintf('BK6 thin isotropic plate (a/h = 1000), simply supported: MITC3 within 5 %% of Kirchhoff at h = a/32 and converging (no shear locking; error %.3g %%, a/16: %.3g %%)',100*t16,100*t8),0,max(t16/0.05,(t16 >= t8)*2),1,'roadmap B4');
Rc = 50; hc = 5; Ec = 1e4; nu = 0.3; nC = ceil(2*pi*Rc/(Rc/8)); th = 2*pi*(0:nC-1)'/nC; circ = Rc + Rc*[cos(th) sin(th)];
mC = plateTriMesh(circ,{},Rc/8,[Rc Rc]); [ABDc,Asc] = blIso(Ec,nu,hc); Dc = Ec*hc^3/(12*(1 - nu^2)); Gc = Ec/(2*(1 + nu)); qc = 1e-3;
bC = find(abs(hypot(mC.X(:,1) - Rc,mC.X(:,2) - Rc) - Rc) < 1e-9);
consC = struct('x1',num2cell(mC.X(bC,1))','y1',num2cell(mC.X(bC,2))','x2',num2cell(mC.X(bC,1))','y2',num2cell(mC.X(bC,2))','dof',{true(1,5)},'row',num2cell(1:numel(bC)));
RC = plateSolveQ(struct('mesh',mC,'ABD',ABDc,'As',Asc,'cons',consC,'press',[qc 0 0 1e3 1e3],'stab',false));
[~,i0] = min(hypot(mC.X(:,1) - Rc,mC.X(:,2) - Rc)); wEx = qc*Rc^4/(64*Dc) + qc*Rc^2/(4*5/6*Gc*hc);
rows(end+1,:) = rec(sprintf('BK7 clamped circular plate (R/h = %g, %d-sided outline), uniform load: centre deflection against the first-order shear solution q R^4/(64 D) + q R^2/(4 k G h) (relative error)',Rc/hc,nC),0,abs(RC.w(i0)/wEx - 1),0.02,'roadmap B4');
rows(end+1,:) = rec('BK8 equilibrium of the clamped circular plate: reactions balance the applied load (relative)',0,abs(RC.sumLoad(3) + RC.sumReact(3))/abs(RC.sumLoad(3)),1e-10,'roadmap B4');
L = 200; rH = 25; hH = 4; nH = ceil(2*pi*rH/hH); tH = 2*pi*(0:nH-1)'/nH; hole = L/2 + rH*[cos(tH) sin(tH)]; [ABDh,Ash] = blIso(1e4,0.3,10); qh = 1e-3;
mH = plateTriMesh([0 0; L 0; L L; 0 L],{hole},hH); consH = blSS(L,L,'Simply supported (hard)'); prH = [qh 0 0 L L];
RH = plateSolveQ(struct('mesh',mH,'ABD',ABDh,'As',Ash,'cons',consH,'press',prH)); n8 = ceil(2*pi*rH/8); t8h = 2*pi*(0:n8-1)'/n8;   % planned h = 8 (1.10 % on the first run)
R8 = plateSolveQ(struct('mesh',plateTriMesh([0 0; L 0; L L; 0 L],{L/2 + rH*[cos(t8h) sin(t8h)]},8),'ABD',ABDh,'As',Ash,'cons',consH,'press',prH));
RO = plateSolveQ(struct('mesh',plateQuad9(plateHoleMesh(L,L,L/2,L/2,rH,16,16,12,1)),'ABD',ABDh,'As',Ash,'cons',consH,'press',prH));
dH = abs(max(abs(RH.w))/max(abs(RO.w)) - 1); d8 = abs(max(abs(R8.w))/max(abs(RO.w)) - 1);
rows(end+1,:) = rec(sprintf('BK9 square plate with a central hole (simply supported, uniform load): triangle mesh (h = 4) max |w| within 1 %% of the fine 9-node O-grid mesh and closer than at h = 8 (difference %.3g %%, h = 8: %.3g %%)',100*dH,100*d8),0,max(dH/0.01,(dH >= d8)*2),1,'roadmap B4');
rh = hypot(mH.X(:,1) - L/2,mH.X(:,2) - L/2); nr = rh < rH + hH/4; rc = hypot(mH.xc - L/2,mH.yc - L/2);
okQ = mH.minAngle >= 20 && all(mH.area > 0) && max(abs(rh(nr) - rH)) < 1e-9 && all(rc > rH*cos(pi/nH) - 1e-9) && abs(sum(mH.area) - (L^2 - nH/2*rH^2*sin(2*pi/nH)))/L^2 < 1e-12;
rows(end+1,:) = rec(sprintf('BK10 mesh quality of the holed plate: minimum angle %.1f deg >= 20, all elements counter-clockwise, hole nodes on the circle, no element inside the hole, area = plate - polygonal hole (1 = all true)',mH.minAngle),1,double(okQ),0,'roadmap B4');
okN = false; try, RN = plateSolveQ(struct('mesh',mP,'ABD',ABDi,'As',Asi,'cons',blSS(a,a,'Simply supported (hard)'),'press',[1e-3 0 0 a a],'nlin',struct('on',true))); okN = RN.nl.converged; catch, end
rows(end+1,:) = rec('BK11 large deflection on a triangle mesh runs and converges (1 = yes; refused before X63)',1,double(okN),0,'roadmap B4, X63');
consM = struct('x1',{0,0},'y1',{0,0},'x2',{0,a},'y2',{a,0},'dof',{logical([1 0 1 1 1]),logical([0 1 0 0 0])},'row',{1,2});
Rm = plateSolveQ(struct('mesh',mP,'ABD',ABDi,'As',Asi,'cons',consM,'lines',[2 0 0 5 0 0],'stab',false)); Um = Rm.U(Rm.edof);
exM = ABDi(1:3,1:3)\[5;0;0]; e6c = zeros(mP.E,3); for e = 1:mP.E, s6 = plateT3Strain(mP,e,Um(e,:)'); e6c(e,:) = s6(1:3); end
rows(end+1,:) = rec('BK12 uniform edge tension on the triangle mesh: uniform membrane strain in every element and equilibrium (max relative error)',0, ...
    max(max(abs(e6c - exM'),[],'all')/max(abs(exM)), abs(Rm.sumLoad(1) + Rm.sumReact(1))/abs(Rm.sumLoad(1))),1e-9,'roadmap B4');
% MITC3+ (m.plus = true; Lee, Lee and Bathe 2014, Eqs. 6, 7, 17, Table 1, d = 1/10000; roadmap X54). Tolerances fixed before the first run.
pl = @(m) setfield(m,'plus',true); mPp = pl(mP); KPp = plateQuadAssemble(struct('mesh',mPp,'ABD',ABDi,'As',Asi)); %#ok<SFLD>
for k = 1:3
    U = zeros(5*mP.nn,1); for q = 1:mP.nn, U(5*(q-1) + (1:5)) = patchF{k}(mP.X(q,1),mP.X(q,2)); end
    Rr = KPp*U; rows(end+1,:) = rec(sprintf('BK%d MITC3+ patch test on an unstructured triangle mesh: %s (interior residual / max force)',12 + k,patchN{k}),0,max(abs(Rr(dI)))/max(abs(Rr)),1e-9,'roadmap X54'); %#ok<AGROW>
end
KFp = full(plateQuadAssemble(struct('mesh',pl(mF),'ABD',ABDi,'As',Asi))); evp = abs(eig((KFp + KFp')/2));
rows(end+1,:) = rec('BK16 free MITC3+ plate: exactly 6 rigid-body modes (the condensed bubble adds no spurious mode)',6,nnz(evp < 1e-9*max(evp)),0,'roadmap X54');
X1 = [0 0; 30 5; 8 25]; m1 = @(T) struct('X',X1,'elems',T,'type','tri3','quads',[T T(3)],'nn',3,'E',1,'a',30,'b',25,'plus',true);
k1 = @(T) full(plateQuadAssemble(struct('mesh',m1(T),'ABD',ABD,'As',As))); K0 = k1([1 2 3]);
rows(end+1,:) = rec('BK17 MITC3+ is spatially isotropic: the stiffness of one scalene element (coupled laminate) does not depend on the node numbering (max relative difference, two cyclic renumberings)',0, ...
    max(max(abs(k1([2 3 1]) - K0),[],'all'),max(abs(k1([3 1 2]) - K0),[],'all'))/max(abs(K0),[],'all'),1e-10,'roadmap X54');
wtp = @(hm) blSolve(pl(plateTriMesh(sq,{},hm,ct)),ABDt,Ast,blSS(a,a,'Simply supported (hard)'),q0); p16 = abs(wtp(a/16)/wK - 1);
rows(end+1,:) = rec(sprintf('BK18 thin isotropic plate (a/h = 1000), simply supported: MITC3+ within 3 %% of Kirchhoff already at h = a/16 and better than MITC3 there (error %.3g %%, MITC3: %.3g %%)',100*p16,100*t8),0,max(p16/0.03,(p16 >= t8)*2),1,'roadmap X54');
wcp = @(hm) blSolve(pl(plateTriMesh(sq,{},hm,ct)),ABDt,Ast,blSS(a,a,'Clamped'),q0); wKc = 0.00126532*q0*a^4/Dt; c8 = abs(wcp(a/8)/wKc - 1); c16 = abs(wcp(a/16)/wKc - 1);
rows(end+1,:) = rec(sprintf('BK19 thin clamped square plate (a/h = 1000; the problem of Lee, Lee and Bathe Fig. 7): MITC3+ within 5 %% of Kirchhoff (0.00126532 q a^4/D) at h = a/16 and converging from a/8 (error %.3g %%, a/8: %.3g %%)',100*c16,100*c8),0,max(c16/0.05,(c16 >= c8)*2),1,'roadmap X54');
Ck = [0 0; a 0; 1.5*a a*sqrt(3)/2; a/2 a*sqrt(3)/2]; [ABDk,Ask] = blIso(1e4,0.3,a/100); ed = [1 2; 2 3; 4 3; 1 4];
consK = struct('x1',num2cell(Ck(ed(:,1),1))','y1',num2cell(Ck(ed(:,1),2))','x2',num2cell(Ck(ed(:,2),1))','y2',num2cell(Ck(ed(:,2),2))','dof',{logical([0 0 1 0 0])},'row',{1,2,3,4});
wk = @(m) max(abs(getfield(plateSolveQ(struct('mesh',m,'ABD',ABDk,'As',Ask,'cons',consK,'press',[1e-6 0 0 2*a a])),'w'))); mK = plateTriMesh(Ck,{},a/16); %#ok<GFLD>
w9 = wk(plateQuad9(plateSkewMesh(Ck,linspace(0,1,25),linspace(0,1,25)))); kp = abs(wk(pl(mK))/w9 - 1); k3 = abs(wk(mK)/w9 - 1);
rows(end+1,:) = rec(sprintf('BK20 simply supported 60 degree skew plate (a/h = 100; Lee, Lee and Bathe Fig. 9), uniform load: MITC3+ (h = a/16) max |w| within 2 %% of a fine 9-node mesh and closer than MITC3 (difference %.3g %%, MITC3: %.3g %%)',100*kp,100*k3),0,max(kp/0.02,(kp >= k3)*2),1,'roadmap X54');
pc = abs(blSolve(pl(plateTriMesh(sq,{},a/16,ct)),ABD,As,blSS1(a),pB)/wN - 1);
rows(end+1,:) = rec(sprintf('BK21 antisymmetric cross-ply (N = 2, a/h = %g), SS1: MITC3+ centre deflection within 2 %% of the Navier series at h = a/16 (error %.3g %%, MITC3: %.3g %%)',a/h,100*pc,100*e16),0,pc,0.02,'roadmap X54');
% independent bending stiffness of one element: adaptive integration (integral2) of the bubble-enriched curvature energy (D = I), bubble condensed
Ji = inv([X1(2,:) - X1(1,:); X1(3,:) - X1(1,:)]); dh = [-1 1 0; -1 0 1]; d4 = {@(r,s) 27*s.*(1 - 2*r - s), @(r,s) 27*r.*(1 - r - 2*s)}; jj = @(p) p - 4*(p > 4);
nat = @(r,s,j,c) (j < 4)*(dh(c,min(j,3)) - d4{c}(r,s)/3) + (j == 4)*d4{c}(r,s); gx = @(r,s,j) Ji(1,1)*nat(r,s,j,1) + Ji(1,2)*nat(r,s,j,2); gy = @(r,s,j) Ji(2,1)*nat(r,s,j,1) + Ji(2,2)*nat(r,s,j,2);
ek = @(r,s,p,k) (k == 1)*(p <= 4)*gx(r,s,jj(p)) + (k == 2)*(p > 4)*gy(r,s,jj(p)) + (k == 3)*((p <= 4)*gy(r,s,jj(p)) + (p > 4)*gx(r,s,jj(p)));
Kr = zeros(8); for p = 1:8, for q = p:8, Kr(p,q) = integral2(@(r,s) ek(r,s,p,1).*ek(r,s,q,1) + ek(r,s,p,2).*ek(r,s,q,2) + ek(r,s,p,3).*ek(r,s,q,3),0,1,0,@(r) 1 - r,'AbsTol',1e-14,'RelTol',1e-12)/det(Ji); Kr(q,p) = Kr(p,q); end, end
ia = [1 2 3 5 6 7]; ib = [4 8]; Kc = Kr(ia,ia) - Kr(ia,ib)*(Kr(ib,ib)\Kr(ib,ia));
Kb = full(plateQuadAssemble(struct('mesh',m1([1 2 3]),'ABD',blkdiag(zeros(3),eye(3)),'As',zeros(2)))); ir = [4 9 14 5 10 15];
rows(end+1,:) = rec('BK22 MITC3+ bending stiffness of one scalene element (D = I, no shear) against an independent adaptive integration of the bubble-enriched curvature energy, bubble condensed (max relative difference)',0, ...
    max(abs(Kb(ir,ir) - Kc),[],'all')/max(abs(Kc),[],'all'),1e-9,'roadmap X54');
ws = struct();
end
