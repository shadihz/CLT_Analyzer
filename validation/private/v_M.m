function [rows,ws] = v_M(rows)
% M. mesh layer (B0) and graded meshes (B1)
fx_ = fixture('A'); Dx = fx_.Dx; Eiso = fx_.Eiso; Ri = fx_.Ri; h = fx_.h;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b; rho = fx_.rho;
fx_ = fixture('C2'); Fs = fx_.Fs; Li0 = fx_.Li0; NM0 = fx_.NM0; Ri0 = fx_.Ri0;
tg = gradedLines(100,16,4,'ends');
rows(end+1,:) = rec('M1 graded node lines: largest / smallest element = ratio',4,max(diff(tg))/min(diff(tg)),1e-12,'closed form');
rows(end+1,:) = rec('M2 graded node lines end exactly at the plate length [mm]',100,tg(end),1e-12,'closed form');
xg = gradedLines(a,16,3,'ends'); yg = gradedLines(b,16,3,'ends'); xcg = gradedLines(a,16,3,'centre'); ycg = gradedLines(b,16,3,'centre');
mU = plateMesh(struct('a',a,'b',b,'nx',16,'ny',16));
rows(end+1,:) = rec('M3 uniform mesh needs one element matrix only (distinct element sizes)',1,size(mU.sizes,1),0,'mesh layer');
mG = plateMesh(struct('a',a,'b',b,'nx',16,'ny',16,'xs',xg,'ys',yg));
[~,~,xiG,~] = plateLocate(mG,xg(5) + 0.25*(xg(6) - xg(5)),50);
rows(end+1,:) = rec('M4 point lookup on a graded mesh: local coordinate xi of a point at 1/4 of element 5',-0.5,xiG,1e-12,'closed form');
PG = ssPlateInput(Ri,Li,a,b,16,16); PG.xs = xg; PG.ys = yg; PG.press = [1 0 0 a b]; ResG = plateSolve(PG);
rows(end+1,:) = rec('M5 graded mesh, uniform pressure: w_center [mm]',0.00406*a^4/Dx,ResG.w(9,9),0.015,'thin-plate series solution');
rows(end+1,:) = rec('M6 graded mesh: vertical equilibrium |loads + reactions|/|loads|',0,abs(ResG.sumLoad(3)+ResG.sumReact(3))/abs(ResG.sumLoad(3)),1e-6,'absolute (every node on a support is constrained)');
aM = 150; bM = 100; qM = 10;
PG = ssPlateInput(Ri,Li,aM,bM,24,16); PG.xs = gradedLines(aM,24,4,'ends'); PG.ys = gradedLines(bM,16,4,'centre');
PG.cons = struct('x1',0,'y1',0,'x2',0,'y2',bM,'dof',[true false true true true],'row',1); PG.lines = [2 0 0 qM 0 0];
ResG = plateSolve(PG);
rows(end+1,:) = rec('M7 graded mesh, in-plane tension (patch test): u = q a/(E h) [mm]',qM*aM/(Eiso*h),mean(ResG.u(end,:)),1e-5,'uniform strain is reproduced on any mesh');
PG = ssPlateInput(Ri,Li,a,b,16,16); PG.xs = xg; PG.ys = yg; PG.analysis = 'modal'; PG.nmodes = 3; PG.stab = false; PG.I = [rho*h 0 rho*h^3/12];
ResG = plateSolve(PG);
rows(end+1,:) = rec('M8 graded mesh: first natural frequency [Hz]',(pi/2)*(1/a^2 + 1/b^2)*sqrt(Dx/(rho*h)),ResG.modal.f(1),0.015,'thin-plate formula');
PG = ssPlateInput(Ri,Li,a,b,16,16); PG.xs = xg; PG.ys = yg; PG.analysis = 'buckle'; PG.nmodes = 2; PG.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0];
ResG = plateSolve(PG);
rows(end+1,:) = rec('M9 graded mesh: buckling load factor (Ncr per 1 N/mm)',4*pi^2*Dx/b^2,ResG.buck.lambda(1),0.015,'Ncr = 4 pi^2 D / b^2');
PG = ssPlateInput(Ri,Li,a,b,16,16); PG.xs = xcg; PG.ys = ycg; PG.press = [1 0 0 a b]; ResG = plateSolve(PG); RecG = plateRecover(ResG,Ri,Li,Fs,NM0);
rows(end+1,:) = rec('M10 graded mesh: bending stress sigma_x at the centre surface [MPa]',6*0.0479*a^2/h^2,mean(abs(RecG.sgx([120 121 136 137],1))),0.03,'Mx = 0.0479 q a^2 (nu = 0.3)');
PG = ssPlateInput(Ri0,Li0,a,b,16,16); PG.cons = PG.cons(1:2); PG.xs = xg; PG.press = [1 0 0 a b];
ResG = plateSolve(PG); RecG = plateRecover(ResG,Ri0,Li0,Fs,NM0); ieG = 4 + 7*16;
rows(end+1,:) = rec('M11 graded mesh: interlaminar shear tau_xz at the mid interface [MPa]',1.5*(a/2 - RecG.xc(ieG))/h,abs(RecG.txz(ieG,1)),0.05,'beam theory 1.5 Q/h (cylindrical bending), 3-point derivative');
PG = ssPlateInput(Ri0,Li0,a,b,15,16); PG.cons = PG.cons(1:2); PG.xs = gradedLines(a,15,3,'ends');
PG.cons(3) = struct('x1',a/2,'y1',0,'x2',a/2,'y2',b,'dof',typeFlags('Pinned / soft SS (w only)','v'),'row',3);
PG.press = [1 0 0 a b]; ResG = plateSolve(PG);
rows(end+1,:) = rec('M12 graded mesh: line support BETWEEN nodes, reaction [N]',0.625*a*b,abs(ResG.react(3,3)),0.02,'two-span continuous strip: R = 5/8 q a b (nu = 0)');
ws = struct();
end
