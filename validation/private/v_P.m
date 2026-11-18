function [rows,ws] = v_P(rows)
% P. mesh-convergence tool (roadmap A4)
fx_ = fixture('A'); Dx = fx_.Dx; Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
eR = richardsonEstimate(10 + 3*[4 2 1].^2,2);                     % f = f_inf + C h^p with p = 2, f_inf = 10
rows(end+1,:) = rec('P1 Richardson: observed order of an exact h^2 sequence',2,eR.p,1e-10,'closed form');
rows(end+1,:) = rec('P2 Richardson: extrapolated value of an exact h^2 sequence',10,eR.fext,1e-10,'closed form');
rows(end+1,:) = rec('P3 Richardson: an up-and-down sequence is flagged oscillating',1,double(strcmp(richardsonEstimate([1 3 2],2).status,'oscillating')),0,'no estimate');
rows(end+1,:) = rec('P4 Richardson: a growing change is flagged diverging',1,double(strcmp(richardsonEstimate([1 2 4],2).status,'diverging')),0,'no estimate');
ssP = ssPlateInput(Ri,Li,a,b,8,8); ssP.press = [1 0 0 a b];
cvS = plateConvergence(ssP,[1 2 4]);
rows(end+1,:) = rec('P5 convergence study, SS plate: observed order of max |w|',2,cvS.est(1).p,0.25,'MITC4 deflection converges with order 2');
rows(end+1,:) = rec('P6 convergence study, SS plate: extrapolated max |w| vs thin-plate series [mm]',0.00406*a^4/Dx,cvS.est(1).fext,0.005,'thin-plate series (shear adds about 0.3 %)');
rows(end+1,:) = rec('P7 convergence study, SS plate: global quantities pass the 2 percent target',2,nnz(cvS.pass),0,'max |w| and strain energy');
bigP = ssP; bigP.nx = 60; bigP.ny = 60; tryBig = 0;
try, plateConvergence(bigP,[1 2 4]); catch, tryBig = 1; end
rows(end+1,:) = rec('P8 convergence study refuses a finest mesh above 40000 elements',1,tryBig,0,'safety limit');
ws = struct();
ws.cvS = cvS;
ws.ssP = ssP;
end
