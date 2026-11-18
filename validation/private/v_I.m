function [rows,ws] = v_I(rows)
% I. transverse shear inputs G13, G23 (roadmap A1): shear stiffness As = kappa * sum(Qshear * t)
fx_ = fixture('PRE'); H = fx_.H; M = fx_.M; nm = fx_.nm;
hI = 2; kp = 5/6; MI = M; MI.G13 = 5; MI.G23 = 3;             % GPa, deliberately different from G12 and E2/2.8
AsI = @(Mx,ang,Hx) shearStiffness(cltAnalyze(Mx,makeLaminate(Mx,nm,ang,hI),zeros(6,1),0,Hx),makeLaminate(Mx,nm,ang,hI),kp);
A0 = AsI(MI,0,H); A90 = AsI(MI,90,H); A45 = AsI(MI,45,H);
rows(end+1,:) = rec('I1 [0] ply: As(1,1) = kappa*G13*h [N/mm]',kp*5e3*hI,A0(1,1),1e-9,'closed form');
rows(end+1,:) = rec('I2 [90] ply: As(1,1) = kappa*G23*h [N/mm]',kp*3e3*hI,A90(1,1),1e-9,'closed form');
rows(end+1,:) = rec('I3 [45] ply: As(1,2) = kappa*(G13-G23)*c*s*h [N/mm]',kp*(5e3-3e3)*0.5*hI,A45(1,2),1e-9,'closed form');
ML = rmfield(MI,{'G13','G23'}); AL = AsI(ML,0,H);               % material set without the new fields (old models, own code)
rows(end+1,:) = rec('I4 legacy material set: As(1,1) uses G13 = G12 [N/mm]',kp*M.G12*1e3*hI,AL(1,1),1e-9,'backward compatibility');
rows(end+1,:) = rec('I5 legacy material set: As(2,2) uses G23 = E2/2.8 [N/mm]',kp*M.E2*1e3/2.8*hI,AL(2,2),1e-9,'backward compatibility');
HI = defaultEnv(); HI.on = true; HI.T = 120; HI.Tsf = 23; HI.Mc = 1; HI.degrade = true;
RI = cltAnalyze(MI,makeLaminate(MI,nm,0,hI),zeros(6,1),0,HI); AH = shearStiffness(RI,makeLaminate(MI,nm,0,hI),kp);
rows(end+1,:) = rec('I6 hot/wet: shear stiffness retention = matrix retention factor',RI.H.factor(1),AH(1,1)/A0(1,1),1e-9,'G13 degrades like G12');
libI = materialLibrary(); metI = strcmp(libI(:,1),'Metals (isotropic)');
rows(end+1,:) = rec('I7 library: materials with G13 or G23 not positive',0,nnz(cell2mat(libI(:,22)) <= 0 | cell2mat(libI(:,23)) <= 0),0,'count');
rows(end+1,:) = rec('I8 library metals: G13 = G23 = G12 (max deviation [GPa])',0,max(max(abs([cell2mat(libI(metI,22)) cell2mat(libI(metI,23))] - cell2mat(libI(metI,5))))),1e-12,'isotropy');
ws = struct();
end
