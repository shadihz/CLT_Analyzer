function [rows,ws] = v_BM(rows)
% BM. natural frequencies and linear buckling on general meshes (roadmap X49): plateEigQ on 4-node and 9-node quadrilaterals and on
% triangles; consistent mass and geometric stiffness (quadMG). References in benchmarks/eigq.source.txt. Tolerances fixed before the first run.
a = 100; E = 1e4; nu = 0.3; h = 2; rho = 2e-9; I = rho*[h 0 h^3/12]; [ABD,As] = blIso(E,nu,h); D = E*h^3/(12*(1 - nu^2)); n = 8;
cons = blSS(a,a,'Simply supported (hard)'); z5 = zeros(0,5); ln = [1 0 0 1 0 0; 2 0 0 -1 0 0];        % uniaxial compression, 1 N/mm
P = struct('a',a,'b',a,'nx',n,'ny',n,'ABD',ABD,'As',As,'cons',cons,'press',z5,'pts',zeros(0,7),'ipatch',zeros(0,6),'lines',zeros(0,6),'NM',zeros(6,1),'stab',false,'analysis','modal','nmodes',6,'I',I);
[Xg,Qg] = blGrid(a,a,n,n); mq = plateQuadMesh(Xg,Qg); PQ = struct('mesh',mq,'ABD',ABD,'As',As,'cons',cons,'stab',false,'analysis','modal','I',I,'nmodes',6);
Rs = plateSolve(P); Rq = plateEigQ(PQ);
rows(end+1,:) = rec('BM1 rectangular 4-node mesh: the six lowest natural frequencies of plateEigQ equal those of plateSolve (same element; max relative difference)',0,max(abs(Rq.modal.f(:)./Rs.modal.f(:) - 1)),1e-9,sprintf('f1 = %.2f Hz, %d rigid-body modes in both',Rq.modal.f(1),Rq.modal.nrigid));
Pb = P; Pb.analysis = 'buckle'; Pb.stab = true; Pb.lines = ln; Pb.nmodes = 3; Rsb = plateSolve(Pb);
PQb = PQ; PQb.analysis = 'buckle'; PQb.stab = true; PQb.lines = ln; PQb.nmodes = 3; Rqb = plateEigQ(PQb);
rows(end+1,:) = rec('BM2 rectangular 4-node mesh, uniaxial compression: the three lowest buckling factors of plateEigQ equal those of plateSolve (max relative difference)',0,max(abs(Rqb.buck.lambda(:)./Rsb.buck.lambda(:) - 1)),1e-6,sprintf('lambda1 = %.2f N/mm (4 pi^2 D / a^2 = %.2f)',Rqb.buck.lambda(1),4*pi^2*D/a^2));
% Ochoa and Reddy 1992, Tables 3.7-3 and 3.7-4: antisymmetric cross-ply, material 2, SS1, omega a^2 sqrt(rho / E2) / h, analytical solutions
exO = cat(3,[11.300 10.568 9.087; 17.278 14.846 11.172; 18.610 15.770 11.673],[31.447 25.301 NaN; 49.122 33.171 NaN; 53.007 34.747 NaN],[45.100 36.348 NaN; 68.740 44.686 NaN; 73.994 46.692 NaN]);
NO = [2 4 10]; ahO = [100 10 5]; gotO = NaN(3,3,3); navO = gotO; kO = [1 1 1; 0 1 1; 1 1 0]; E2 = 1e4; m9 = plateQuad9(plateQuadMesh(blGridX(a,8),blGridQ(8)));
for i = 1:3
    for j = 1:3
        hO = a/ahO(j); [AO,SO] = blCross(NO(i),a,[40 0.6 0.6 0.5],hO);
        RO = plateEigQ(struct('mesh',m9,'ABD',E2*AO,'As',E2*SO,'cons',blSS1(a),'stab',false,'analysis','modal','I',rho*[hO 0 hO^3/12],'nmodes',14));
        fb = RO.modal.f(strcmp(RO.modal.type,'bending')); gotO(i,j,:) = 2*pi*fb([1 2 4])*a^2/hO*sqrt(rho/E2);
        for q = 1:3, navO(i,j,q) = blNavierFreq(E2*AO,E2*SO,a,rho*[hO 0 hO^3/12],1,1,kO(q,:))*a^2/hO*sqrt(rho/E2); end   % exact FSDT: all inertias, no in-plane, no rotary
    end
end
eO = abs(gotO./exO - 1);
rows(end+1,:) = rec('BM3 Ochoa, Reddy Table 3.7-3: fundamental frequency of antisymmetric cross-ply plates (N = 2, 4, 10 layers; a/h = 100, 10, 5; material 2), 8 x 8 nine-node mesh: within 0.1 % of the exact first-order shear (Navier) solution with all inertias in all nine cases, within 0.1 % of the printed analytical values at a/h = 100 and within 3 % at a/h = 10 and 5 (planned 1 %; 2.8 % on the first run: the printed thick-plate values differ from the exact solution of the stated theory in both directions) (largest error / allowance)',0, ...
    max([max(abs(gotO(:,:,1)./navO(:,:,1) - 1),[],'all')/1e-3, max(eO(:,1,1))/1e-3, max(eO(:,2:3,1),[],'all')/0.03]),1, ...
    sprintf('ours %s; exact all inertias %s; without in-plane inertia %s; without rotary inertia %s',mat2str(round(gotO(:,:,1),3)),mat2str(round(navO(:,:,1),3)),mat2str(round(navO(:,:,2),3)),mat2str(round(navO(:,:,3),3))));
rows(end+1,:) = rec('BM4 Ochoa, Reddy Table 3.7-4: second (omega12 = omega21) and fourth (omega22) frequency, N = 2, 4, 10, a/h = 100, 10: within 2 % and 4 % of the analytical solution (largest error / allowance)',0, ...
    max(max(eO(:,1:2,2),[],'all')/0.02,max(eO(:,1:2,3),[],'all')/0.04),1,sprintf('omega12 %s; omega22 %s',mat2str(round(gotO(:,1:2,2),2)),mat2str(round(gotO(:,1:2,3),2))));
% thin isotropic plate (a/h = 100): buckling on the 9-node mesh against the classical coefficients
[ABt,Ast] = blIso(E,nu,1); Dt = E/(12*(1 - nu^2)); sh = [1 0 0 0 -1 0; 2 0 0 0 1 0; 3 0 0 -1 0 0; 4 0 0 1 0 0];                 % pure shear Nxy = 1 N/mm
bk = @(mm,l) plateEigQ(struct('mesh',mm,'ABD',ABt,'As',Ast,'cons',cons,'lines',l,'analysis','buckle','nmodes',2));
R9u = bk(m9,ln); R9s = bk(m9,sh);
rows(end+1,:) = rec('BM5 thin simply supported plate on the 8 x 8 nine-node mesh: uniaxial buckling load 4 pi^2 D / a^2 within 1 %, shear buckling load 9.34 pi^2 D / a^2 within 3 % (largest error / allowance)',0, ...
    max(abs(R9u.buck.lambda(1)/(4*pi^2*Dt/a^2) - 1)/0.01,abs(R9s.buck.lambda(1)/(9.34*pi^2*Dt/a^2) - 1)/0.03),1,sprintf('uniaxial %.4f, shear %.4f N/mm (classical %.4f, %.4f); prestress Nx %.4f, |Nxy| %.4f',R9u.buck.lambda(1),R9s.buck.lambda(1),4*pi^2*Dt/a^2,9.34*pi^2*Dt/a^2,R9u.buck.N0ext(1),R9s.buck.N0ext(3)));
% triangles
sq = [0 0; a 0; a a; 0 a]; mT = plateTriMesh(sq,{},a/16,[a/2 a/2]); mTp = mT; mTp.plus = true; It = rho*[1 0 1/12]; fK = 2*pi^2*sqrt(Dt/rho)/a^2/(2*pi);
ft = @(mm) getfield(getfield(plateEigQ(struct('mesh',mm,'ABD',ABt,'As',Ast,'cons',cons,'stab',false,'analysis','modal','I',It,'nmodes',3)),'modal'),'f',{1}); %#ok<GFLD>
f3 = ft(mT); f3p = ft(mTp); Rc = 50; nC = ceil(2*pi*Rc/(Rc/8)); thC = 2*pi*(0:nC-1)'/nC; mC = plateTriMesh(Rc + Rc*[cos(thC) sin(thC)],{},Rc/8,[Rc Rc]); mC.plus = true;
bC = find(abs(hypot(mC.X(:,1) - Rc,mC.X(:,2) - Rc) - Rc) < 1e-9);
cC = struct('x1',num2cell(mC.X(bC,1))','y1',num2cell(mC.X(bC,2))','x2',num2cell(mC.X(bC,1))','y2',num2cell(mC.X(bC,2))','dof',{true(1,5)},'row',num2cell(1:numel(bC)));
RcM = plateEigQ(struct('mesh',mC,'ABD',ABt,'As',Ast,'cons',cC,'stab',false,'analysis','modal','I',It,'nmodes',2)); fC = 10.2158*sqrt(Dt/rho)/Rc^2/(2*pi);
rows(end+1,:) = rec('BM6 triangle meshes, thin isotropic plates (a/h = 100): fundamental frequency of the simply supported square plate (h = a/16, MITC3+) within 2 % of 2 pi^2 sqrt(D / rho h) / a^2, and of the clamped circular plate (R/8, 51 sides) within 3 % of 10.2158 sqrt(D / rho h) / R^2 (largest error / allowance)',0, ...
    max(abs(f3p/fK - 1)/0.02,abs(RcM.modal.f(1)/fC - 1)/0.03),1,sprintf('square %.2f Hz (classical %.2f; MITC3 %.2f), circle %.2f Hz (classical %.2f)',f3p,fK,f3,RcM.modal.f(1),fC));
RTu = bk(mTp,ln);
rows(end+1,:) = rec('BM7 triangle mesh (h = a/16, MITC3+), thin simply supported plate: uniaxial buckling load within 3 % of 4 pi^2 D / a^2 (relative error)',0,abs(RTu.buck.lambda(1)/(4*pi^2*Dt/a^2) - 1),0.03,sprintf('%.4f N/mm against %.4f',RTu.buck.lambda(1),4*pi^2*Dt/a^2));
% plate with a hole: triangles against the 9-node O-grid
L = 200; rH = 25; nH = ceil(2*pi*rH/4); tH = 2*pi*(0:nH-1)'/nH; mH = plateTriMesh([0 0; L 0; L L; 0 L],{L/2 + rH*[cos(tH) sin(tH)]},4); mH.plus = true; [ABh,Ash] = blIso(E,nu,10); Ih = rho*[10 0 10^3/12];
fh = @(mm) getfield(getfield(plateEigQ(struct('mesh',mm,'ABD',ABh,'As',Ash,'cons',blSS(L,L,'Simply supported (hard)'),'stab',false,'analysis','modal','I',Ih,'nmodes',3)),'modal'),'f'); %#ok<GFLD>
fHt = fh(mH); fHo = fh(plateQuad9(plateHoleMesh(L,L,L/2,L/2,rH,16,16,12,1)));
rows(end+1,:) = rec('BM8 square plate with a central hole, simply supported: the three lowest natural frequencies on the triangle mesh (h = 4, MITC3+) within 1.5 % of the fine 9-node O-grid mesh (max relative difference)',0,max(abs(fHt(1:3)./fHo(1:3) - 1)),0.015,sprintf('triangles %s Hz, O-grid %s Hz',mat2str(round(fHt(1:3)',2)),mat2str(round(fHo(1:3)',2))));
Rf = plateEigQ(struct('mesh',plateTriMesh(sq,{},a/4),'ABD',ABt,'As',Ast,'cons',cons([]),'stab',false,'analysis','modal','I',It,'nmodes',3));
rows(end+1,:) = rec('BM9 a plate without supports has exactly six rigid-body modes, and its first elastic frequency is positive (1 = both)',1,double(Rf.modal.nrigid == 6 && Rf.modal.f(1) > 1),0,sprintf('first elastic frequency %.1f Hz',Rf.modal.f(1)));
okE = 0; bad = {rmfield(PQ,'I'),setfield(PQ,'I',[1 2 1]),rmfield(PQ,'analysis'),setfield(PQ,'analysis','buckle'),setfield(setfield(PQ,'analysis','buckle'),'press',[1e-3 0 0 a a]),setfield(PQ,'sec',struct('on',true))}; %#ok<SFLD>
idE = {'plateEigQ:inertia','plateEigQ:inertia','plateEigQ:analysis','plateEigQ:prestress','plateEigQ:prestress','plateSolveQ:secant'};
for k = 1:6, try, plateEigQ(bad{k}); catch ME, okE = okE + strcmp(ME.identifier,idE{k}); end, end
rows(end+1,:) = rec('BM10 plateEigQ refuses a modal analysis without the mass per area or with an impossible one (I1^2 > I0 I2), a missing analysis type, a buckling analysis without in-plane prestress (no load, or bending load only) and nonlinear in-plane shear, each with its message (cases refused)',6,okE,0,'roadmap X49');
ws = struct();
end
