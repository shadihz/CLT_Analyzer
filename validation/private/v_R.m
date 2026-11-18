function [rows,ws] = v_R(rows)
% R. geometrically nonlinear plate analysis (roadmap E4): large deflection, von Karman
fx_ = fixture('A'); Ri = fx_.Ri; h = fx_.h;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a;
fx_ = fixture('C2'); Fs = fx_.Fs; NM0 = fx_.NM0;
Dnl = Ri.ABD(4,4); A11nl = Ri.ABD(1,1); Lnl = 100; bnl = 10;
fS = typeFlags('Simply supported (hard)','v'); fS(1) = true;                 % immovable simply supported ends
consS = struct('x1',{0,Lnl,0,0},'y1',{0,0,0,bnl},'x2',{0,Lnl,Lnl,Lnl},'y2',{bnl,bnl,0,bnl}, ...
    'dof',{fS,fS,typeFlags('Symmetry plane','h'),typeFlags('Symmetry plane','h')},'row',{1,2,3,4});
stripP = @(q) struct('a',Lnl,'b',bnl,'nx',40,'ny',2,'xs',[],'ys',[],'ABD',Ri.ABD,'As',shearStiffness(Ri,Li,5/6),'press',[q 0 0 Lnl bnl], ...
    'pts',zeros(0,7),'ipatch',zeros(0,6),'lines',zeros(0,6),'NM',zeros(6,1),'stab',true,'analysis','static','nmodes',3,'I',[0 0 0],'cons',consS);
qS = @(wl) wl*h*384*Dnl/(5*Lnl^4);                                         % pressure with a linear centre deflection of wl * h
Pnl = stripP(qS(0.01)); Rlin = plateSolve(Pnl); Pnl.nlin = struct('on',true,'steps',1,'tol',1e-10,'maxit',30); Rnl = plateSolve(Pnl);
rows(end+1,:) = rec('R1 small load: the nonlinear solution equals the linear one (w_lin = 0.01 h)',max(abs(Rlin.w(:))),max(abs(Rnl.w(:))),2e-3,'limit of vanishing load');
for wl = [0.5 4]
    [wex,Nex] = stripImmovable(qS(wl),Lnl,Dnl,A11nl);
    Pnl = stripP(qS(wl)); Pnl.nlin = struct('on',true,'steps',8,'tol',1e-8,'maxit',30); Rnl = plateSolve(Pnl);
    rows(end+1,:) = rec(sprintf('R2 strip with immovable ends, w_lin = %.1f h: centre deflection [mm]',wl),wex,max(abs(Rnl.w(:))),0.005,'exact closed-form large-deflection solution'); %#ok<AGROW>
end
rows(end+1,:) = rec('R3 strip, w_lin = 4 h: Newton iterations per load step stay small (<= 8: 1, else 0)',1,double(Rnl.nl.maxIter <= 8),0,'consistent tangent');
rows(end+1,:) = rec('R4 strip, w_lin = 4 h: vertical equilibrium |loads + reactions|/|loads|',0,abs(Rnl.sumLoad(3) + Rnl.sumReact(3))/abs(Rnl.sumLoad(3)),1e-6,'absolute');
RecN = plateRecover(Rnl,Ri,Li,Fs,NM0);
rows(end+1,:) = rec('R5 strip, w_lin = 4 h: membrane force Nx from stress recovery [N/mm]',Nex,mean(RecN.Nx),0.01,'exact axial force of the strip');
% live cross-check of the calibration table of plateLinearityCheck: square plate, held edges, w_lin = 1 h
xyC = [0 0 0 a; a 0 a a; 0 0 a 0; 0 a a a]; orC = 'vvhh'; consC = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for kk = 1:4, flC = typeFlags('Simply supported (hard)',orC(kk)); flC(1:2) = true; consC(end+1) = struct('x1',xyC(kk,1),'y1',xyC(kk,2),'x2',xyC(kk,3),'y2',xyC(kk,4),'dof',flC,'row',kk); end %#ok<AGROW>
Pc = ssPlateInput(Ri,Li,a,a,20,20); Pc.cons = consC; Pc.press = [1e-3 0 0 a a]; w1 = max(abs(plateSolve(Pc).w(:)));
Pc.press(1) = 1e-3*h/w1; wlinC = max(abs(plateSolve(Pc).w(:))); Pc.nlin = struct('on',true,'steps',12,'tol',1e-8,'maxit',40); wnlC = max(abs(plateSolve(Pc).w(:)));
cLin = plateLinearityCheck(struct('w',wlinC),h,true);
rows(end+1,:) = rec('R6 calibration: linear overestimate at w_lin = 1 h, held edges [percent] (table vs live solver)',100*(wlinC/wnlC - 1),cLin.over,0.1,'re-calibrate plateLinearityCheck if this fails');
ws = struct();
ws.A11nl = A11nl;
ws.Dnl = Dnl;
ws.Lnl = Lnl;
ws.Nex = Nex;
ws.qS = qS;
ws.stripP = stripP;
end
