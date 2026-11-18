function [rows,ws] = v_C(rows)
% C. plate finite elements (isotropic square plate, simply supported on all edges)
fx_ = fixture('A'); Dx = fx_.Dx; Miso = fx_.Miso; Ri = fx_.Ri; h = fx_.h;
a = 100; b = 100; rho = 2700e-12;                       % rho in tonne/mm^3
Li = makeLaminate(Miso,'iso',0,h);
P = ssPlateInput(Ri,Li,a,b,16,16); P.press = [1 0 0 a b];
Res = plateSolve(P);
rows(end+1,:) = rec('C1 uniform pressure: w_center, 16x16 mesh [mm]',0.00406*a^4/Dx,Res.w(9,9),0.015,'thin-plate series solution');
rows(end+1,:) = rec('C2 vertical equilibrium |loads + reactions|/|loads|',0,abs(Res.sumLoad(3)+Res.sumReact(3))/abs(Res.sumLoad(3)),1e-6,'absolute');
P = ssPlateInput(Ri,Li,a,b,32,32); P.press = [1 0 0 a b]; Res = plateSolve(P);
rows(end+1,:) = rec('C3 uniform pressure: w_center, 32x32 mesh [mm]',0.00406*a^4/Dx,Res.w(17,17),0.01,'mesh refinement');
P = ssPlateInput(Ri,Li,a,b,16,16); P.analysis = 'modal'; P.nmodes = 3; P.stab = false; P.I = [rho*h 0 rho*h^3/12];
Res = plateSolve(P);
f1 = (pi/2)*(1/a^2 + 1/b^2)*sqrt(Dx/(rho*h));
rows(end+1,:) = rec('C4 first natural frequency [Hz]',f1,Res.modal.f(1),0.015,'thin-plate formula');
P = ssPlateInput(Ri,Li,a,b,16,16); P.analysis = 'buckle'; P.nmodes = 2;
P.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0];                 % unit compression Nx on the left/right edges
Res = plateSolve(P);
rows(end+1,:) = rec('C5 buckling load factor (Ncr per 1 N/mm)',4*pi^2*Dx/b^2,Res.buck.lambda(1),0.015,'Ncr = 4 pi^2 D / b^2');
ws = struct();
ws.Li = Li;
ws.a = a;
ws.b = b;
ws.rho = rho;
end
