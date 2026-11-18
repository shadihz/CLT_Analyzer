function [rows,ws] = v_C2(rows)
% C (continued). other supports, loads, stress recovery, interlaminar shear, off-node constraints
fx_ = fixture('A'); Dx = fx_.Dx; Ri = fx_.Ri; h = fx_.h;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
fx_ = fixture('PRE'); H = fx_.H;
Fs = defaultFail(1); NM0 = zeros(6,1);
P = ssPlateInput(Ri,Li,a,b,16,16,'Clamped'); P.press = [1 0 0 a b]; Res = plateSolve(P);
rows(end+1,:) = rec('C6 clamped plate, uniform pressure: w_center [mm]',0.00126*a^4/Dx,Res.w(9,9),0.03,'thin-plate (Timoshenko) coefficient 0.00126');
P = ssPlateInput(Ri,Li,a,b,16,16); P.pts = [a/2 b/2 0 0 1000 0 0]; Res = plateSolve(P);
rows(end+1,:) = rec('C7 point load P = 1000 N at the centre: w_center [mm]',0.01160*1000*a^2/Dx,Res.w(9,9),0.03,'thin-plate (Timoshenko) coefficient 0.01160');
P = ssPlateInput(Ri,Li,a,b,16,16); P.press = [1 0 0 a b]; Res = plateSolve(P);
Rec = plateRecover(Res,Ri,Li,Fs,NM0); ie = [120 121 136 137];            % the four elements around the centre
rows(end+1,:) = rec('C8 bending stress sigma_x at the centre surface [MPa]',6*0.0479*a^2/h^2,mean(abs(Rec.sgx(ie,1))),0.03,'Mx = 0.0479 q a^2 (nu = 0.3)');
Mi0 = isotropicMaterial('iso0',70,0,2700); Li0 = makeLaminate(Mi0,'iso0',[0 0],1);   % 2 plies, nu = 0
Ri0 = cltAnalyze(Mi0,Li0,zeros(6,1),0,H);
P = ssPlateInput(Ri0,Li0,a,b,16,16); P.cons = P.cons(1:2); P.press = [1 0 0 a b];   % supports left/right only
Res = plateSolve(P); Rec = plateRecover(Res,Ri0,Li0,Fs,NM0);
ie = 4 + 7*16; xc = 3.5*(a/16);                                          % element 4 of the centre row
rows(end+1,:) = rec('C9 interlaminar shear tau_xz at the mid interface [MPa]',1.5*(a/2 - xc)/h,abs(Rec.txz(ie,1)),0.05,'beam theory 1.5 Q/h (cylindrical bending)');
P = ssPlateInput(Ri0,Li0,a,b,15,16); P.cons = P.cons(1:2);
P.cons(3) = struct('x1',a/2,'y1',0,'x2',a/2,'y2',b,'dof',typeFlags('Pinned / soft SS (w only)','v'),'row',3);
P.press = [1 0 0 a b]; Res = plateSolve(P);
rows(end+1,:) = rec('C10 line support BETWEEN mesh nodes (x = 50, mesh 15): reaction [N]',0.625*a*b,abs(Res.react(3,3)),0.02,'two-span continuous strip: R = 5/8 q a b (nu = 0)');
ws = struct();
ws.Fs = Fs;
ws.Li0 = Li0;
ws.NM0 = NM0;
ws.Ri0 = Ri0;
end
