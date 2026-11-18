function [rows,ws] = v_L(rows)
% L. in-plane stiffness and in-plane load (membrane part of the plate solver)
fx_ = fixture('A'); Eiso = fx_.Eiso; Ri = fx_.Ri; h = fx_.h; nu = fx_.nu;
fx_ = fixture('C'); Li = fx_.Li;
aL = 150; bL = 100; qL = 10; GL = Eiso/(2*(1+nu)); kapL = 10*(1+nu)/(12+11*nu); IL = h*bL^3/12;
PL = ssPlateInput(Ri,Li,aL,bL,60,40);
PL.cons = struct('x1',0,'y1',0,'x2',0,'y2',bL,'dof',[true false true true true],'row',1); PL.lines = [2 0 0 qL 0 0];
ResL = plateSolve(PL);
rows(end+1,:) = rec('L1 in-plane tension: end displacement u = q a/(E h) [mm]',qL*aL/(Eiso*h),mean(ResL.u(end,:)),1e-4,'closed form (free lateral contraction)');
rows(end+1,:) = rec('L2 in-plane tension: support reaction Rx = -q b [N]',-qL*bL,sum(ResL.react(:,1)),1e-4,'force equilibrium');
PL.cons = struct('x1',0,'y1',0,'x2',0,'y2',bL,'dof',typeFlags('Fixed (all DOF)','v'),'row',1); PL.lines = [2 0 0 0 qL 0];
ResL = plateSolve(PL);
dTim = qL*bL*aL^3/(3*Eiso*IL) + qL*bL*aL/(kapL*GL*h*bL);
rows(end+1,:) = rec('L3 in-plane cantilever, end shear: tip v vs Timoshenko beam [mm]',dTim,mean(ResL.v(end,:)),0.02,'beam theory with shear deformation (deep beam, a/b = 1.5)');
ws = struct();
end
