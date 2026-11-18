function [rows,ws] = v_E(rows)
% E. hygrothermal residual stress (closed form, symmetric [A/B/A], equibiaxial, dT = -100 K)
MA = isotropicMaterial('A',70,0.33,0); MB = isotropicMaterial('B',200,0.30,0);
Mh = twoMaterials(MA,MB); Mh.a1 = [23e-6; 12e-6]; Mh.a2 = Mh.a1;
Lh = makeLaminate(Mh,{'A','B','A'},[0 0 0],[1 2 1]);
Hh = defaultEnv(); Hh.on = true; Hh.T = 23; Hh.Tsf = 123;
Rh = cltAnalyze(Mh,Lh,zeros(6,1),0,Hh); dT = -100;
EpA = 70e3/(1-0.33); EpB = 200e3/(1-0.30);
epsf = (EpA*23e-6*dT*2 + EpB*12e-6*dT*2)/(EpA*2 + EpB*2);
rows(end+1,:) = rec('E1 residual stress in the A plies [MPa]',EpA*(epsf - 23e-6*dT),Rh.sigMh(1,1),1e-6,'free laminate strain, force balance');
rows(end+1,:) = rec('E2 residual stress in the B ply [MPa]',EpB*(epsf - 12e-6*dT),Rh.sigMh(3,1),1e-6,'free laminate strain, force balance');
ws = struct();
end
