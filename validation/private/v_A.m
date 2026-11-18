function [rows,ws] = v_A(rows)
% A. laminate theory
fx_ = fixture('PRE'); E1 = fx_.E1; E2 = fx_.E2; G12 = fx_.G12; H = fx_.H; M = fx_.M; n12 = fx_.n12; nm = fx_.nm;
L = makeLaminate(M,nm,[0 45 -45 90 90 -45 45 0],0.125);
R = cltAnalyze(M,L,zeros(6,1),0,H);
rows(end+1,:) = rec('A1 quasi-isotropic laminate: Gxy = Ex/(2(1+nu_xy))',R.Ex/(2*(1+R.nuxy)),R.Gxy,1e-6,'closed-form property');
rows(end+1,:) = rec('A2 quasi-isotropic laminate: Ey/Ex',1,R.Ey/R.Ex,1e-6,'closed-form property');
rows(end+1,:) = rec('A3 symmetric laminate: |B|/(h|A|)',0,norm(R.B)/(R.h*norm(R.A)),1e-9,'B = 0 (absolute)');
for th = [15 30 45 60 75]
    c = cosd(th); s = sind(th);
    Eth = 1/(c^4/E1 + (1/G12 - 2*n12/E1)*s^2*c^2 + s^4/E2);
    Rt = cltAnalyze(M,makeLaminate(M,nm,th,1),zeros(6,1),0,H);
    rows(end+1,:) = rec(sprintf('A4 off-axis modulus Ex at %d deg [MPa]',th),Eth,Rt.Ex,1e-6,'textbook off-axis formula'); %#ok<AGROW>
end
R0 = cltAnalyze(M,makeLaminate(M,nm,0,1),zeros(6,1),0,H);
R90 = cltAnalyze(M,makeLaminate(M,nm,90,1),zeros(6,1),0,H);
rows(end+1,:) = rec('A5 UD [0]: laminate alpha_x = alpha_1',M.a1,R0.alphaLam(1),1e-9,'free thermal expansion');
rows(end+1,:) = rec('A6 UD [0]: laminate alpha_y = alpha_2',M.a2,R0.alphaLam(2),1e-9,'free thermal expansion');
rows(end+1,:) = rec('A7 UD [90]: laminate alpha_x = alpha_2',M.a2,R90.alphaLam(1),1e-9,'free thermal expansion');
Miso = isotropicMaterial('iso',70,0.3,2700); Eiso = 70e3; nu = 0.3; h = 2;
Ri = cltAnalyze(Miso,makeLaminate(Miso,'iso',0,h),zeros(6,1),0,H);
Dx = Eiso*h^3/(12*(1-nu^2));
rows(end+1,:) = rec('A8 isotropic plate: A11 [N/mm]',Eiso*h/(1-nu^2),Ri.A(1,1),1e-9,'closed form');
rows(end+1,:) = rec('A9 isotropic plate: D11 [N.mm]',Dx,Ri.D(1,1),1e-9,'closed form');
rows(end+1,:) = rec('A10 isotropic plate: D12/D11 = nu',nu,Ri.D(1,2)/Ri.D(1,1),1e-9,'closed form');
ws = struct();
ws.Dx = Dx;
ws.Eiso = Eiso;
ws.Miso = Miso;
ws.Ri = Ri;
ws.c = c;
ws.h = h;
ws.nu = nu;
ws.s = s;
ws.th = th;
end
