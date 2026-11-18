function [rows,ws] = v_AR(rows)
% AR. refined zigzag plate element (roadmap D5 stage 2): against the closed form (rztNavier) and 3-D elasticity (Pagano's sandwich, layA of rows AA)
fx_ = fixture('AA'); MSw = fx_.MSw; RA = fx_.RA; layA = fx_.layA; q0A = fx_.q0A;
fx_ = fixture('AL'); LL = fx_.LL; ML = fx_.ML; RL = fx_.RL;
fx_ = fixture('AO'); PO6 = fx_.PO6;
fx_ = fixture('AP'); LH = fx_.LH; PZ = fx_.PZ; RH = fx_.RH; RZ = fx_.RZ;
fx_ = fixture('PRE'); H = fx_.H;
LSw = makeLaminate(MSw,{'fA','cA','fA'},[0 0 0],[0.1 0.8 0.1]); RZs = rztStiffness(RA,LSw); aR = [4 10 100]; wR = zeros(1,3); sR = wR; tR = wR;
for kR = 1:3
    aa = aR(kR); PR = ssPlateInput(RA,LSw,aa,aa,40,40); dR = aa/40; [XR,YR] = ndgrid(dR*(1:39),dR*(1:39)); PR.theory = 'rzt'; PR.rzt = RZs;
    PR.pts = [XR(:) YR(:) zeros(numel(XR),2) q0A*sin(pi*XR(:)/aa).*sin(pi*YR(:)/aa)*dR^2 zeros(numel(XR),2)];
    RsR = plateSolve(PR); RcR = plateRecover(RsR,RA,LSw,defaultFail(),zeros(6,1)); cR = abs(RcR.xc - aa/2) < dR & abs(RcR.yc - aa/2) < dR;
    wR(kR) = RsR.w(21,21); sR(kR) = mean(abs(RcR.sgx(cR,6))); tR(kR) = max(abs(RcR.txz(:,1)));
    if kR == 2, PR10 = PR; RsR10 = RsR; end
end
sN10 = rztNavier(RA,LSw,10,10,q0A); sgN = sN10.sig(0.5,3); sP = {paganoExact(layA,4,1),paganoExact(layA,10,1),paganoExact(layA,100,1)}; sg10 = sP{2}.sig(3,0.5); tg10 = sP{2}.sig(2,0);
rows(end+1,:) = rec('AR1 sandwich a/h = 10: RZT element w = closed-form RZT [mm]',sN10.w,wR(2),0.005,'40 x 40, sine load');
rows(end+1,:) = rec('AR2 sandwich a/h = 10: RZT element top-face sigma_x = closed-form RZT [MPa]',abs(sgN(1)),sR(2),0.01,'zigzag term in the recovery');
rows(end+1,:) = rec('AR3 sandwich a/h = 4: RZT element w against 3-D elasticity (normalised)',100*sP{1}.w(0)/4^4,100*1e4/(q0A*4^4)*wR(1),0.02,'FSDT 3.4 %');
rows(end+1,:) = rec('AR4 sandwich a/h = 10: RZT element top-face sigma_x against 3-D elasticity (normalised)',abs(sg10(1))/10^2,sR(2)/(q0A*10^2),0.05,'FSDT 14 %');
rows(end+1,:) = rec('AR5 thin sandwich a/h = 100: RZT element w against 3-D elasticity, no locking (normalised)',100*sP{3}.w(0)/100^4,100*1e4/(q0A*100^4)*wR(3),0.005,'');
PR6 = PZ; PR6.theory = 'rzt'; PR6.rzt = rztStiffness(RH,LH);
rows(end+1,:) = rec('AR6 one material: RZT element = FSDT element with shear factor 1, centre w [mm]',RZ.w(21,21),plateSolve(PR6).w(21,21),1e-8,'no zigzag');
PC = ssPlateInput(RA,LSw,10,10,10,10,'Clamped'); PC.press = [q0A 0 0 10 10]; PC.theory = 'rzt'; PC.rzt = RZs; RsC = plateSolve(PC); bC = true(11); bC(2:end-1,2:end-1) = false;
rows(end+1,:) = rec('AR7 clamped edges hold both zigzag amplitudes, a simply supported edge only the tangential one (1 = yes)',1, ...
    double(all(RsC.psx(bC) == 0) && all(RsC.psy(bC) == 0) && all(RsR10.psy(1,:) == 0) && any(abs(RsR10.psx(1,2:end-1)) > 0)),0,'psi follows the rotation flags');
PR8 = PO6; PR8.theory = 'rzt'; PR8.rzt = rztStiffness(RL,LL); R8 = plateSolve(PR8); R6f = plateSolve(PO6);
rows(end+1,:) = rec('AR8 membrane patch test on a graded mesh: RZT = FSDT (max difference / max |u|)',0,max(abs([R8.u(:) - R6f.u(:); R8.v(:) - R6f.v(:)]))/max(abs(R6f.u(:))),1e-10,'constant stress state');
rows(end+1,:) = rec('AR9 sandwich a/h = 10: core shear stress from the interface recovery against 3-D elasticity (normalised)',abs(tg10(4))/10,tR(2)/(q0A*10),0.05,'equilibrium recovery with the zigzag term');
gotR = {};
for vR = 1:3
    PRx = PR10;
    if vR == 1, PRx.analysis = 'modal'; elseif vR == 2, PRx.nlin = struct('on',true,'steps',2,'tol',1e-6,'maxit',30); else, PRx.cut = [2 5 5 1 0]; PRx.map = [8 8 4 1.5]; end
    try, if vR == 3, plateSolveHole(PRx); else, plateSolve(PRx); end, gotR{end+1} = ''; catch ME, gotR{end+1} = ME.identifier; end %#ok<AGROW>
end
rows(end+1,:) = rec('AR10 RZT with natural frequencies, large deflection or the exact mesh is refused with plateSolve:theory (count)',3,nnz(strcmp(gotR,'plateSolve:theory')),0,strjoin(gotR,', '));
L30 = makeLaminate(ML,ML.name{1},[30 30 30 30],2.5); R30 = cltAnalyze(ML,L30,zeros(6,1),0,H); P30 = PZ; P30.ABD = R30.ABD; P30.As = shearStiffness(R30,L30,1);
P30r = P30; P30r.theory = 'rzt'; P30r.rzt = rztStiffness(R30,L30);
rows(end+1,:) = rec('AR11 plies all at 30 degrees: no zigzag, RZT = FSDT with shear factor 1 incl. the q45 shear coupling, centre w [mm]',plateSolve(P30).w(21,21),plateSolve(P30r).w(21,21),1e-8,'Tessler, Di Sciuva, Gherlone 2010: full ply shear matrix');
ws = struct();
ws.LSw = LSw;
ws.PR10 = PR10;
ws.PR8 = PR8;
ws.R8 = R8;
ws.RZs = RZs;
ws.RsR10 = RsR10;
end
