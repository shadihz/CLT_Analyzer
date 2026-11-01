function ex = exampleLibrary()
% Module: materials (public)  |  used by: <GUI>
m = matNames(); off = [0 23 177 0 0]; z6 = zeros(1,6); ex = {};
% ---- basic layups
ex{end+1} = mkEx('Basic | Quasi-isotropic [0/45/-45/90]s - tension',m.T300,[0 45 -45 90 90 -45 45 0],0.125,[300 0 0 0 0 0],off);
ex{end+1} = mkEx('Basic | Cross-ply [0/90/0] - biaxial load',m.T300,[0 90 0],0.125,[200 100 0 0 0 0],off);
ex{end+1} = mkEx('Basic | Angle-ply [45/-45]s - in-plane shear',m.T300,[45 -45 -45 45],0.125,[0 0 150 0 0 0],off);
ex{end+1} = mkEx('Basic | Unidirectional [0]8 - longitudinal tension',m.T300,zeros(1,8),0.125,[900 0 0 0 0 0],off);
ex{end+1} = mkEx('Basic | Unidirectional [90]8 - transverse tension (matrix)',m.T300,90*ones(1,8),0.125,[30 0 0 0 0 0],off);
ex{end+1} = mkEx('Basic | [+-45]2s tension test (in-plane shear)',m.T300,[45 -45 45 -45 -45 45 -45 45],0.125,[100 0 0 0 0 0],off);
ex{end+1} = mkEx('Basic | Antisymmetric [45/-45] - bending-twisting',m.T300,[45 -45],0.125,[0 0 0 2 0 0],off);
ex{end+1} = mkEx('Basic | Unsymmetric [0/30/60/-30/90] - combined loads',m.T300,[0 30 60 -30 90],0.125,[150 50 30 5 0 0],off);
ex{end+1} = mkEx('Basic | Hexagonal quasi-isotropic [0/60/-60]s',m.T300,[0 60 -60 -60 60 0],0.125,[300 0 0 0 0 0],off);
ex{end+1} = mkEx('Basic | Hybrid carbon/glass [0/45/G90/45/0]',{m.T300,m.T300,m.Egl,m.T300,m.T300},[0 45 90 45 0],0.125,[250 0 0 0 0 0],off);
% ---- aerospace
ex{end+1} = mkEx('Aerospace | Wing skin [45/0/-45/90]2s IM7/8552 - compression + shear',m.IM7, ...
    [45 0 -45 90 45 0 -45 90 90 -45 0 45 90 -45 0 45],0.131,[-500 0 100 0 0 0],off);
ex{end+1} = mkEx('Aerospace | Spar web [+-45]2s IM7/8552 - shear flow',m.IM7,[45 -45 45 -45 -45 45 -45 45],0.131,[0 0 150 0 0 0],off);
ex{end+1} = mkEx('Aerospace | HOT/WET quasi-isotropic: 121 C, 1.5 % moisture',m.T300,[0 45 -45 90 90 -45 45 0],0.125,[-300 0 100 0 0 0],[1 121 177 1.5 1]);
ex{end+1} = mkEx('Aerospace | Reference for previous: 23 C, dry',m.T300,[0 45 -45 90 90 -45 45 0],0.125,[-300 0 100 0 0 0],[1 23 177 0 1]);
ex{end+1} = mkEx('Aerospace | Residual cure stresses [0/90]s - 154 K cool-down',m.T300,[0 90 90 0],0.125,z6,[1 23 177 0 0]);
ex{end+1} = mkEx('Aerospace | Cool-down warpage of unsymmetric [0/90]',m.T300,[0 90],0.125,z6,[1 23 177 0 0]);
ex{end+1} = mkEx('Aerospace | Cryogenic exposure [0/45/-45/90]s at -150 C',m.T300,[0 45 -45 90 90 -45 45 0],0.125,[100 0 0 0 0 0],[1 -150 177 0 0]);
% ---- space
ex{end+1} = mkEx('Space | Near-zero-CTE tube wall [0/60/-60]s M55J at -150 C',m.M55J,[0 60 -60 -60 60 0],0.1,z6,[1 -150 23 0 0]);
ex{end+1} = mkEx('Space | Antenna reflector carbon fabric [0/45]s, -120 C',m.CFab,[0 45 45 0],0.25,[100 0 0 0 0 0],[1 -120 23 0 0]);
% ---- industrial
ex{end+1} = mkEx('Pressure vessel | Filament-wound pipe [+-55]s E-glass, internal pressure (Ny = 2Nx)',m.Egl,[55 -55 -55 55],0.5,[100 200 0 0 0 0],off);
ex{end+1} = mkEx('Pressure vessel | Same pipe, 80 C and 1 % moisture',m.Egl,[55 -55 -55 55],0.5,[100 200 0 0 0 0],[1 80 125 1 1]);
ex{end+1} = mkEx('Marine | Hull panel CSM/WR/CSM/WR/CSM polyester - bending, 40 C seawater', ...
    {m.CSM,m.WR,m.CSM,m.WR,m.CSM},zeros(1,5),[0.7 0.6 0.7 0.6 0.7],[0 0 0 150 0 0],[1 40 23 1.5 1]);
ex{end+1} = mkEx('Wind energy | Blade spar cap [45/-45/0_6/-45/45] E-glass/epoxy',m.Egl,[45 -45 0 0 0 0 0 0 -45 45],0.5,[600 0 0 0 0 0],[1 40 125 1 1]);
ex{end+1} = mkEx('Automotive | Glass fabric [0/45]2s - tension',m.GFab,[0 45 45 0],0.25,[150 0 0 0 0 0],off);
% ---- hybrids / special
ex{end+1} = mkEx('Hybrid | GLARE-3 style Al/[0/90]/Al/[90/0]/Al, cured at 120 C', ...
    {m.Al2024,m.Glare,m.Glare,m.Al2024,m.Glare,m.Glare,m.Al2024},[0 0 90 0 90 0 0], ...
    [0.3 0.125 0.125 0.3 0.125 0.125 0.3],[400 0 0 0 0 0],[1 23 120 0 0]);
ex{end+1} = mkEx('Hybrid | Kevlar/carbon impact skin [K/C0/C45/C-45]s', ...
    {m.K49,m.T300,m.T300,m.T300,m.T300,m.T300,m.T300,m.K49},[0 0 45 -45 -45 45 0 0], ...
    [0.15 0.125 0.125 0.125 0.125 0.125 0.125 0.15],[200 0 0 0 0 0],off);
ex{end+1} = mkEx('Hybrid | Boron/epoxy doubler [0/+-45/0]s',m.B,[0 45 -45 0 0 -45 45 0],0.125,[400 0 0 0 0 0],off);
ex{end+1} = mkEx('Thermoplastic | Carbon/PEEK [0/90]2s residual stress (Tsf = 143 C)',m.PEEK,[0 90 0 90 90 0 90 0],0.14,[100 0 0 0 0 0],[1 23 143 0 0]);
ex{end+1} = mkEx('Thermoplastic | Carbon/PPS QI at 80 C (close to Tg)',m.PPS,[0 45 -45 90 90 -45 45 0],0.14,[200 0 0 0 0 0],[1 80 90 0 1]);
ex{end+1} = mkEx('Natural fibre | Flax/epoxy [0/90]s, wet (2 % moisture)',m.Flax,[0 90 90 0],0.3,[60 0 0 0 0 0],[1 23 120 2 1]);
ex{end+1} = mkEx('Moisture swelling of unsymmetric [0/90] - 1.5 % moisture',m.T300,[0 90],0.125,z6,[1 23 23 1.5 0]);
ex{end+1} = mkEx('Sandwich | Carbon faces [0/90]s on 20 mm Divinycell H100 - compression + bending',{m.T300,m.T300,m.T300,m.T300,m.H100,m.T300,m.T300,m.T300,m.T300},[0 90 90 0 0 0 90 90 0],[0.25 0.25 0.25 0.25 20 0.25 0.25 0.25 0.25],[-200 0 0 50 0 0],off);
end
