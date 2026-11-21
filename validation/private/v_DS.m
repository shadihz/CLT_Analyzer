function [rows,ws] = v_DS(rows)
% DS. initial geometric imperfection in the large-deflection solve (roadmap X79, plan docs/plans/X79.md): a stress-free w0 shaped as the
%   lowest buckling mode (P.nlin.imp = max |w0| in mm). References: the small-deflection amplification (N/Ncr)/(1 - N/Ncr) of the plate's
%   own buckling mode, grid = general mesh, and H.-T. Hu 1995 (Finite Elem. Anal. Des. 19, Figs. 3-5; digitised, benchmarks/x79.source.txt).
%   Tolerances fixed in the plan before the first run.
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); z6 = zeros(6,1); a = 200;
nlT = struct('on',true,'steps',10,'tol',1e-10,'maxit',30);
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,z6,0,HI); hB = RB.h;
PB = biPlate(RB,LB,a,a,8,8,[]); PB.cons = struct('x1',{0,a,0,0,0,a},'y1',{0,0,0,a,0,0},'x2',{0,a,a,a,0,a},'y2',{a,a,0,a,0,0}, ...
    'dof',{logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4,5,6});
ln = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0];                              % uniform compression N [N/mm] on x = 0 and x = a
Pk = PB; Pk.lines = ln(1); Pk.analysis = 'buckle'; Pk.nmodes = 1; NcrG = plateSolve(Pk).buck.lambda(1);
% DS1 an imperfection of zero is no imperfection
P1 = PB; P1.lines = ln(0.5*NcrG); P1.nlin = nlT; P0 = P1; P0.nlin.imp = 0;
rows(end+1,:) = rec('DS1 imperfection amplitude 0 = no imperfection (large deflection, [0/90]s plate at half the buckling load; 1 = identical results)',1,double(isequaln(plateSolve(P1),plateSolve(P0))),0,'roadmap X79');
% DS2 small-deflection amplification on the grid, 4-node, nine-node and MITC3 meshes
amp = @(S) S.w(abs(S.w0) == max(abs(S.w0)))./S.w0(abs(S.w0) == max(abs(S.w0)));
f = [0.25 0.5 0.75]; e2 = zeros(4,3); ty = [4 9 3];
for k = 1:3, Pa = PB; Pa.lines = ln(f(k)*NcrG); Pa.nlin = nlT; Pa.nlin.imp = 1e-4*hB; e2(1,k) = max(abs(amp(plateSolve(Pa))/(f(k)/(1 - f(k))) - 1)); end
for j = 1:3
    m = drMesh(a,a,8,8,ty(j),0.2); Pq = drPQ(Pk,m); Pq.nmodes = 1; NcrQ = plateEigQ(Pq).buck.lambda(1);
    for k = 1:3, Pa = PB; Pa.lines = ln(f(k)*NcrQ); Pa.nlin = nlT; Pa.nlin.imp = 1e-4*hB; e2(j + 1,k) = max(abs(amp(plateSolveQ(drPQ(Pa,m)))/(f(k)/(1 - f(k))) - 1)); end
end
rows(end+1,:) = rec('DS2 imperfect simply supported [0/90]s plate at N/Ncr = 0.25, 0.5, 0.75 (imperfection 1e-4 h, the buckling mode): additional deflection / w0 = (N/Ncr) / (1 - N/Ncr) on the grid, distorted 4-node, nine-node and MITC3 meshes (max relative error)',0, ...
    max(e2(:)),1e-3,sprintf('roadmap X79: per mesh %s',mat2str(max(e2,[],2)',3)));
% DS3 grid = general mesh on Hu's [45/-45]2s plate, linear and nonlinear shear
a45 = [45 -45 45 -45 -45 45 -45 45]; a90 = [90 0 90 0 0 90 0 90]; Kh = (7.31e-9)^(-1/3); hH = 8*1.02;
PL = dsHu(a45,16,[]); PN = dsHu(a45,16,[Kh 3]); e3 = zeros(1,2); Pc = {PL,PN}; Nc = [4000 2000];
for k = 1:2
    Ph = Pc{k}; Ph.lines = ln(Nc(k)); Ph.nlin = nlT; Ph.nlin.imp = 0.001*hH;
    e3(k) = drCompare(plateSolve(Ph),plateSolveQ(drPQ(Ph,drMesh(Ph.a,Ph.b,16,16,4,0))),@(S) [S.u(:) S.v(:) S.w(:) S.bx(:) S.by(:)]);
end
rows(end+1,:) = rec('DS3 Hu [45/-45]2s plate with imperfection 0.001 h: plateSolveQ on the grid nodes = plateSolve, linear and nonlinear shear (max relative displacement difference)',0,max(e3),1e-8,'roadmap X79');
% DS4 a postbuckled imperfect plate: the in-plane point supports carry nothing and the plate has buckled
P4 = PB; P4.lines = ln(1.5*NcrG); P4.nlin = nlT; P4.nlin.tol = 1e-8; P4.nlin.imp = 0.01*hB; S4 = plateSolve(P4);
rows(end+1,:) = rec('DS4 [0/90]s plate at 1.5 times the buckling load, imperfection 0.01 h: in-plane reactions / applied edge force, and the plate has buckled (max |w| above h; error)',0, ...
    max(abs(S4.react(5:6,1:2)),[],'all')/(1.5*NcrG*a) + double(max(abs(S4.w(:))) < hB),1e-6,sprintf('roadmap X79: max |w| = %.2f h',max(abs(S4.w(:)))/hB));
% DS5 linear buckling loads of Hu's plates (Fig. 3)
P90 = dsHu(a90,16,[]); e5 = zeros(1,2); Pb = {PL,P90}; ref = [85.4 67.4];
for k = 1:2, Q = Pb{k}; Q.lines = ln(1); Q.analysis = 'buckle'; Q.nmodes = 1; e5(k) = plateSolve(Q).buck.lambda(1)/100/ref(k) - 1; end
rows(end+1,:) = rec('DS5 Hu 1995 Fig. 3: linear buckling loads of the simply supported [45/-45]2s and [90/0]2s plates, 85.4 and 67.4 kN/cm (16 x 16 grid; max relative error)',0,max(abs(e5)),0.03, ...
    sprintf('roadmap X79: %+.2f %% and %+.2f %%',100*e5(1),100*e5(2)));
% DS6 / DS7 Hu 1995 Fig. 5 ([45/-45]2s), DS8 Fig. 4 ([90/0]2s): N at the digitised end shortenings
cv = struct('on',true,'steps',40,'power',1,'tol',1e-8,'maxit',30,'imp',0.001*hH);
u6 = -0.10:-0.05:-0.45; N6 = [16.3 24.3 31.7 39.4 47.0 54.5 62.0 68.9]; c6 = 1:5;    % checked up to -0.30 cm (strain about 3 %), the rest reported
Q = PL; Q.lines = ln(8200); Q.nlin = cv; e6 = dsCurve(plateSolve(Q),8200,u6,false)./N6 - 1;
rows(end+1,:) = rec('DS6 Hu 1995 Fig. 5, [45/-45]2s, linear shear, imperfection 0.001 h (prebuckling: the plate does not buckle in this range): N at u_x = -0.10 ... -0.30 cm (digitised; max relative error)',0,max(abs(e6(c6))),0.05, ...
    sprintf('roadmap X79: %s %% at -0.10 ... -0.45 (beyond -0.30 reported only: Hu softens at large strain)',mat2str(round(100*e6,1))));
u7 = -0.20:-0.05:-0.45; N7 = [20.2 22.65 25.1 26.8 28.5 29.6]; c7 = 1:3;
Q = PN; Q.lines = ln(3200); Q.nlin = cv; e7 = dsCurve(plateSolve(Q),3200,u7,false)./N7 - 1;
rows(end+1,:) = rec('DS7 Hu 1995 Fig. 5, nonlinear shear (S6666 = 7.31 GPa^-3; in-plane shear softening, the plate does not buckle): N at u_x = -0.20 ... -0.30 cm (digitised; max relative error)',0,max(abs(e7(c7))),0.05, ...
    sprintf('roadmap X79: %s %% at -0.20 ... -0.45 (beyond -0.30 reported only)',mat2str(round(100*e7,1))));
u8 = -0.08:-0.04:-0.20; N8 = [48.0 69.0 80.6 92.0];
Q = P90; Q.lines = ln(9500); Q.nlin = cv; NL8 = dsCurve(plateSolve(Q),9500,u8,true); Q = dsHu(a90,16,[Kh 3]); Q.lines = ln(9500); Q.nlin = cv; NN8 = dsCurve(plateSolve(Q),9500,u8,true);
rows(end+1,:) = rec('DS8 Hu 1995 Fig. 4, [90/0]2s, linear shear, imperfection 0.001 h, buckling and postbuckling: N at u_x (loaded corner) = -0.08 ... -0.20 cm within 5 % of the digitised curve (max relative error)',0, ...
    max(abs(NL8./N8 - 1)),0.05,sprintf('roadmap X79: %s %%; nonlinear / linear shear %s %% (Hu: nearly equal; reported, ROADMAP)',mat2str(round(100*(NL8./N8 - 1),1)),mat2str(round(100*(NN8./NL8 - 1),1))));
% DS9 refusals
ok = 0; b = {PB,PB,PB}; for k = 1:3, b{k}.nlin = nlT; b{k}.nlin.imp = 0.1; b{k}.lines = ln(0.5*NcrG); end
b{1}.nlin.on = false; b{2}.analysis = 'transient'; b{3}.lines = zeros(0,6); b{3}.press = [1e-3 0 0 a a];
for k = 1:3, try, plateSolve(b{k}); catch ME, ok = ok + strcmp(ME.identifier,'plateSolve:imperfection'); end, end
rows(end+1,:) = rec('DS9 an imperfection is refused without large deflection, with transient analysis and without in-plane compression (no buckling mode; refused)',3,ok,0,'roadmap X79');
% DS10 the y and shear terms of the imperfection and the stress-free initial shape (added after the mutation lever)
L2 = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0; 3 0 0 0 N 0; 4 0 0 0 -N 0]; LS = @(S) [1 0 0 0 -S 0; 2 0 0 0 S 0; 3 0 0 -S 0 0; 4 0 0 S 0 0];
cs = {L2,LS}; m = drMesh(a,a,8,8,4,0.2); e10 = zeros(2,2);
for c = 1:2
    Pc = PB; Pc.lines = cs{c}(1); Pc.analysis = 'buckle'; Pc.nmodes = 1; Nc = plateSolve(Pc).buck.lambda(1); NcQ = plateEigQ(drPQ(Pc,m)).buck.lambda(1);
    Pa = PB; Pa.lines = cs{c}(0.5*Nc); Pa.nlin = nlT; Pa.nlin.imp = 1e-4*hB; Pq = Pa; Pq.lines = cs{c}(0.5*NcQ);
    e10(c,:) = [max(abs(amp(plateSolve(Pa)) - 1)), max(abs(amp(plateSolveQ(drPQ(Pq,m))) - 1))];
end
Pf = PB; Pf.lines = ln(1e-3*NcrG); Pf.nlin = nlT; Pf.nlin.imp = 2*hB; Sf = plateSolve(Pf);
rows(end+1,:) = rec('DS10 imperfect [0/90]s plate at half the buckling load of biaxial (Nx = Ny) and pure shear (Nxy) compression: additional deflection / w0 = 1 on the grid and a distorted 4-node mesh; and an imperfection of 2 h at 1e-3 Ncr stays nearly undeformed (w / w0 below 1e-2, |u| below 1e-3 mm: the initial shape is stress free; max error)',0, ...
    max(e10(:)) + double(max(abs(Sf.w(:)))/max(abs(Sf.w0(:))) > 1e-2 || max(abs(Sf.u(:))) > 1e-3),1e-3, ...
    sprintf('roadmap X79: %s; stress-free w / w0 %.2g, max |u| %.2g mm; added after the mutation lever (the y / shear imperfection terms and theta0^2 were unseen)',mat2str(e10(:)',2),max(abs(Sf.w(:)))/max(abs(Sf.w0(:))),max(abs(Sf.u(:)))));
ws = struct();
end
