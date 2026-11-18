function [rows,ws] = v_S(rows)
% S. strain report, first-ply failure load and clamped-edge flag (from the investigation of the large-deflection results)
fx_ = fixture('A'); Ri = fx_.Ri; h = fx_.h;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a;
fx_ = fixture('C2'); Fs = fx_.Fs; NM0 = fx_.NM0;
fx_ = fixture('PRE'); H = fx_.H;
fx_ = fixture('R'); A11nl = fx_.A11nl; Dnl = fx_.Dnl; Lnl = fx_.Lnl; Nex = fx_.Nex; qS = fx_.qS; stripP = fx_.stripP;
Pq = stripP(qS(4)); Pq.nlin = struct('on',true,'steps',8,'tol',1e-8,'maxit',30); Rq = plateSolve(Pq); Rcq = plateRecover(Rq,Ri,Li,Fs,NM0);
icq = find(abs(Rcq.xc - 50) < 1.3 & abs(Rcq.yc - 5) < 3,1); kq = sqrt(Nex/Dnl); wppq = -qS(4)/Nex + qS(4)/Nex/cosh(kq*Lnl/2);
rows(end+1,:) = rec('S1 ply strains of the large-deflection strip: membrane strain at the centre = N/A11 (exact N)',Nex/A11nl,(Rcq.ep1(icq,1) + Rcq.ep1(icq,2))/2,2e-3,'exact closed form');
rows(end+1,:) = rec('S2 ply strains of the large-deflection strip: bending strain at the centre = (h/2)|w''''| (exact)',h/2*abs(wppq),abs(Rcq.ep1(icq,2) - Rcq.ep1(icq,1))/2,5e-3,'exact closed form');
Mwk = isotropicMaterial('weak',70,0.3,2700); Mwk.Xt = 40; Mwk.Xc = 40; Mwk.Yt = 40; Mwk.Yc = 40; Mwk.S = 25;
Lwk = makeLaminate(Mwk,'weak',0,h); Rwk = cltAnalyze(Mwk,Lwk,zeros(6,1),0,H);       % same stiffness as Ri, low strength: fails early
Rw = plateSolve(Pq); Rcw = plateRecover(Rw,Rwk,Lwk,Fs,NM0); ffw = plateFailureLoad(Rw,Rcw,Rwk,Lwk,Fs,NM0);
Pw2 = stripP(qS(4)*ffw.lambda); Pw2.nlin = Pq.nlin; fiw = max(plateRecover(plateSolve(Pw2),Rwk,Lwk,Fs,NM0).FImax);
rows(end+1,:) = rec('S3 large deflection: failure index when the strip is re-solved at the load found by plateFailureLoad',1,fiw,0.03,'load-history interpolation');
Pw3 = Pq; Pw3.nlin = []; Rwl = plateSolve(Pw3); Rcwl = plateRecover(Rwl,Rwk,Lwk,Fs,NM0); ffl = plateFailureLoad(Rwl,Rcwl,Rwk,Lwk,Fs,NM0);
fil = max(plateRecover(plateSolve(stripP(qS(4)*ffl.lambda)),Rwk,Lwk,Fs,NM0).FImax);
rows(end+1,:) = rec('S4 linear analysis: failure index when the strip is re-solved at the load found by plateFailureLoad',1,fil,1e-6,'strength ratio');
xyF = [0 0 0 a; a 0 a a; 0 0 a 0; 0 a a a]; orF = 'vvhh'; consF = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for kk = 1:4, consF(end+1) = struct('x1',xyF(kk,1),'y1',xyF(kk,2),'x2',xyF(kk,3),'y2',xyF(kk,4),'dof',typeFlags('Fixed (all DOF)',orF(kk)),'row',kk); end %#ok<AGROW>
PF = ssPlateInput(Ri,Li,a,a,16,16); PF.cons = consF; PF.press = [0.001 0 0 a a]; ResF = plateSolve(PF);
accF = plateAccuracy(PF,ResF,h,plateLinearityCheck(ResF,h,true),[],{'near',50,1;'centre',50,50});
rows(end+1,:) = rec('S5 accuracy report: a maximum 1 mm from a clamped edge is NEAR, one in the centre is not',1,double(accF.near(1) && ~accF.near(2)),0,'clamped-edge boundary layer');
rows(end+1,:) = rec('S6 accuracy report mentions the clamped-edge boundary layer',1,double(any(contains(string(accF.lines),'clamped / fixed edges'))),0,'text');
ws = struct();
end
