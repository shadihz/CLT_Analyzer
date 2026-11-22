function [rows,ws] = v_DX(rows)
% DX. transverse-shear stiffness of laminates and the buckling loads of Hu's skew plates (roadmap X85, plan docs/plans/X85.md,
%   benchmarks/x85.source.txt): our FE against the Navier FSDT closed form, the ABAQUS rule (Theory Guide 3.6.8, shearStiffness
%   'abaqus') against its limits, Hu-Tzeng 2000 held out, and a 3-D elasticity check of the shear rules for angle plies.
%   Tolerances fixed in the plan before the first run.
ws = struct();
% DX1 Navier FSDT (hard supports) = FE (hard), 12 specially orthotropic skew-90 points, two shear rules
lay = {repmat(0,1,20),repmat(90,1,20),repmat([0 0 90 0],1,5),repmat([90 90 90 0],1,5)}; e1 = [];
for i = 1:4
    for ab = [0.5 1 2]
        for sh = {0.83,'abaqus'}
            P = duPlate(lay{i},ab,90,1,[],sh{1},true); P.analysis = 'buckle'; P.nmodes = 1;
            e1(end+1) = plateSolveSkew(P).buck.lambda(1)/navierBuck(P.ABD,P.As,100*ab,100,12) - 1; %#ok<AGROW>
        end
    end
end
rows(end+1,:) = rec('DX1 buckling of the simply supported (hard) orthotropic plate, Hu 2006 cases at skew 90 ([0]40, [90]40, [0/0/90/0]5S, [90/90/90/0]5S; a/b = 0.5, 1, 2; K = 0.83 sum(G dz) and the ABAQUS rule): FE against Navier FSDT (max |error|)',0, ...
    max(abs(e1)),0.005,sprintf('roadmap X85: %+.3f ... %+.3f %%',100*min(e1),100*max(e1)));
% DX2 Hu-Tzeng 2000 Figs. 6a, 6b, 9a, 9b at skew 90, held out (digitised before the run; uncertain readings left out)
th = 0:15:90;
H = {[1 -1 1 -1],1,[13.31 15.24 18.94 20.75 18.57 11.12 8.17],1,true(1,7); repmat([1 -1],1,10),1,[1.539 1.713 1.959 2.046 1.784 1.192 0.917],1e-3,true(1,7);
     [1 -1 1 -1],0.5,[43.85 41.81 35.87 27.47 18.58 11.14 8.06],1,logical([0 1 0 1 1 1 1]); repmat([1 -1],1,10),0.5,[4.289 4.016 3.271 2.417 1.697 1.159 0.902],1e-3,logical([0 1 1 1 1 1 1])};
e2 = [];
for p = 1:4
    for j = find(H{p,5})
        P = duPlate(th(j)*H{p,1},H{p,2},90,1,[]); P.analysis = 'buckle'; P.nmodes = 1;
        e2(end+1) = plateSolveSkew(P).buck.lambda(1)*H{p,4}/H{p,3}(j) - 1; %#ok<AGROW>
    end
end
rows(end+1,:) = rec('DX2 held-out Hu-Tzeng 2000 Figs. 6a, 6b, 9a, 9b ([+-theta]2s and [+-theta]10s, a/b = 1 and 0.5, skew 90, 25 markers): linearized buckling loads with the ABAQUS shear rule (max |error|)',0, ...
    max(abs(e2)),0.05,sprintf('roadmap X85: %+.1f ... %+.1f %%',100*min(e2),100*max(e2)));
% DX3 the ABAQUS rule: 5/6 for one homogeneous layer, = 'equilibrium' for a cross-ply laminate, symmetric
M = isotropicMaterial('dxH',128,0.25,1500); M.E2 = 11; M.G12 = 4.48; M.G13 = 4.48; M.G23 = 1.53;
L = makeLaminate(M,'dxH',30,5); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
K6 = shearStiffness(R,L,5/6); d3 = max(max(abs(shearStiffness(R,L,'abaqus') - K6)))/K6(1,1);
L = makeLaminate(M,'dxH',repmat([0 0 90 0 0 90 0 0],1,2),0.125); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
Ka = shearStiffness(R,L,'abaqus'); Ke = shearStiffness(R,L,'equilibrium'); d4 = max(abs(diag(Ka)./diag(Ke) - 1)); d5 = abs(Ka(1,2) - Ka(2,1))/Ka(1,1);
L = makeLaminate(M,'dxH',[30 -30 0 60 0],0.5); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); Ka = shearStiffness(R,L,'abaqus');
d6 = max(max(abs(Ka - dxBrute(R,L))))/Ka(1,1);
rows(end+1,:) = rec('DX3 ABAQUS shear rule: one homogeneous 30-deg layer gives 5/6 sum(G dz) (1e-12), a symmetric cross-ply laminate the equilibrium values (1e-3), K symmetric (1e-12), an unsymmetric laminate the brute-force integral (1e-6) (1 = all)',1, ...
    double(d3 < 1e-12 && d4 < 1e-3 && d5 < 1e-12 && d6 < 1e-6),0,sprintf('roadmap X85: homogeneous %.1e, cross-ply %.1e, symmetry %.1e, brute force %.1e (added after the mutation lever: two mutants of the membrane term survived)',d3,d4,d5,d6));
% DX4 3-D angle-ply strip solution reduces to Pagano's orthotropic one ([0/90/0], S = 4 and 10)
t3 = [1 1 1]/3; e4 = zeros(1,2); S = [4 10];
for i = 1:2
    lp = [paganoLayer(0,1/3) paganoLayer(90,1/3) paganoLayer(0,1/3)];
    e4(i) = 1e3*cylBend3D({dxC6(0),dxC6(90),dxC6(0)},t3,S(i))/paganoExact(lp,S(i),1e6).w(0) - 1;   % dxC6 in MPa, Pagano in E_T = 1
end
rows(end+1,:) = rec('DX4 3-D cylindrical bending of monoclinic layers (cylBend3D) equals Pagano''s orthotropic solution for [0/90/0] at S = 4 and 10 (max |relative difference|)',0, ...
    max(abs(e4)),1e-6,sprintf('roadmap X85: %s',mat2str(e4,2)));
rows = dx5(rows);
end

function rows = dx5(rows)
% DX5 FSDT with each shear rule against 3-D elasticity: angle-ply strips [45/-45]2s and [30/-30]2s, Pagano's material, S = 10 (and 4)
Mp = isotropicMaterial('dxP',25,0.25,1000); Mp.E2 = 1; Mp.G12 = 0.5; Mp.G13 = 0.5; Mp.G23 = 0.2;
ang = {[45 -45 45 -45 -45 45 -45 45],[30 -30 30 -30 -30 30 -30 30]}; ea = []; nt = '';
for i = 1:2
    L = makeLaminate(Mp,'dxP',ang{i},1/8); R = cltAnalyze(Mp,L,zeros(6,1),0,defaultEnv()); C6 = arrayfun(@dxC6,ang{i},'UniformOutput',false);
    for s = [10 4]
        w3 = cylBend3D(C6,ones(1,8)/8,s); e = cellfun(@(k) cylBendFSDT(R.D,shearStiffness(R,L,k),s)/w3 - 1,{0.83,'equilibrium','abaqus'});
        if s == 10, ea(end+1) = e(3); end %#ok<AGROW>
        nt = [nt sprintf('[%d] S %d: 0.83 %+.1f, equilibrium %+.1f, abaqus %+.1f %%; ',ang{i}(1),s,100*e)]; %#ok<AGROW>
    end
end
rows(end+1,:) = rec('DX5 FSDT deflection of angle-ply strips ([45/-45]2s, [30/-30]2s; Pagano material; cylindrical bending, S = 10) with the ABAQUS shear rule against 3-D elasticity (max |error|)',0, ...
    max(abs(ea)),0.05,['roadmap X85: ' nt]);
end

function K = dxBrute(R,L)
% the ABAQUS rule by brute force (independent of abqShear): sigma per unit Mxx / Myy from the section flexibility, tau by cumulative
% trapezoid over 4000 points per layer, F^s = int g g' .* F^i dz, K = inv(F^s)
H = inv(R.ABD); Fs = zeros(2); g0 = [0 0];
for k = 1:numel(L.t)
    z = linspace(R.z(k),R.z(k+1),4001)'; Q = R.Qb(:,:,k); c = cosd(R.th(k)); s = sind(R.th(k)); i = L.mat(k);
    G13 = R.Me.G13(i)*1e3; G23 = R.Me.G23(i)*1e3;
    g = g0 - cumtrapz(z,[Q(1,:)*(H(1:3,4) + z'.*H(4:6,4)); Q(2,:)*(H(1:3,5) + z'.*H(4:6,5))]'); g0 = g(end,:);
    Fi = inv([G13*c^2 + G23*s^2, (G13 - G23)*c*s; (G13 - G23)*c*s, G23*c^2 + G13*s^2]);
    Fs = Fs + [trapz(z,g(:,1).^2) trapz(z,g(:,1).*g(:,2)); trapz(z,g(:,1).*g(:,2)) trapz(z,g(:,2).^2)].*Fi;
end
K = inv(Fs);
end

function C = dxC6(th)
% 3-D stiffness [x y z yz xz xy] of Pagano's ply (E_L 25, E_T 1, G_LT 0.5, G_TT 0.2, nu 0.25, in GPa x 1e3 = MPa) turned by th about z
Sm = zeros(6); Sm(1:3,1:3) = [1/25 -0.01 -0.01; -0.01 1 -0.25; -0.01 -0.25 1]; Sm(4,4) = 1/0.2; Sm(5,5) = 1/0.5; Sm(6,6) = 1/0.5;
m = cosd(th); n = sind(th);
T = [m^2 n^2 0 0 0 -2*m*n; n^2 m^2 0 0 0 2*m*n; 0 0 1 0 0 0; 0 0 0 m n 0; 0 0 0 -n m 0; m*n -m*n 0 0 0 m^2 - n^2];
C = 1e3*T*inv(Sm)*T';
end

function l = paganoLayer(th,t)
% paganoExact layer of Pagano's ply at 0 or 90 deg (normalised, E_T = 1)
C = inv([1/25 -0.01 -0.01; -0.01 1 -0.25; -0.01 -0.25 1]);
if th == 0, l = struct('t',t,'C',C,'G44',0.2,'G55',0.5,'G66',0.5); return; end
l = struct('t',t,'C',C([2 1 3],[2 1 3]),'G44',0.5,'G55',0.2,'G66',0.5);
end
