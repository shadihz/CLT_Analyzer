function [rows,ws] = v_EE(rows)
% EE. transverse-shear factors matched to 3-D cylindrical bending (roadmap X92, plan docs/plans/X92.md): shearStiffness(R,L,'3d',[a b])
%   makes the FSDT strip equal the 3-D strip (cylBend3D, Pagano 1970) in x at a / h and in y at b / h; plate-level checks against
%   Pagano's rectangular cross-ply plate (paganoExact) and Savoia, Reddy 1992 (J. Appl. Mech. 59, S166-S175, Table 1, angle ply).
ws = struct(); Mp = isotropicMaterial('eeP',25,0.25,1000); Mp.E2 = 1; Mp.G12 = 0.5; Mp.G13 = 0.5; Mp.G23 = 0.2;
rows = ee1(rows,Mp); rows = ee2(rows,Mp); rows = ee3(rows,Mp); rows = ee4(rows,Mp);
% EE7 the plate extents the GUI and the Monte Carlo pass to the rule: rectangle, four-sided plate, free outline, general mesh (none)
q = struct('a',300,'b',200,'quadOn',true,'corners',[0 0; 310 20; 290 230; -10 190],'triOn',false); o = struct('a',300,'b',200,'triOn',true,'outline',[5 5; 250 0; 120 180]);
ok = isequal(plateSpan(struct('a',300,'b',200)),[300 200]) && isequal(plateSpan(q),[320 230]) && isequal(plateSpan(o),[245 180]) && isempty(plateSpan(struct('nodes',1)));
rows(end+1,:) = rec('EE7 plate extents for the 3-D matched shear: rectangle sides, four-sided plate corners, free-outline vertices, none for a general mesh (1 = all)',1,double(ok),0,'roadmap X92');
end

function rows = ee1(rows,Mp)
% EE1 cylindrical bending in x and y: FSDT with the matched factors = 3-D, 8 laminates (one unsymmetric) at S = 4, 10, 20
lam = {[45 -45 45 -45 -45 45 -45 45],[30 -30 30 -30 -30 30 -30 30],[0 90 90 0],[0 90 0],[0 45 -45 90 90 -45 45 0], ...
       [45 -45 0 90 90 0 -45 45],[30 -30 0 0 -30 30],[-30 30]}; P = [2 1 3 5 4 6]; e = [];
for c = 1:numel(lam)
    [R,L,C6,t] = eeLam(Mp,lam{c}); C6y = cellfun(@(C) C(P,P),C6,'UniformOutput',false);
    for S = [4 10 20]
        K = shearStiffness(R,L,'3d',[S 2*S]);
        e(end+1) = cylBendFSDT(R.ABD,K,S)/cylBend3D(C6,t,S) - 1;                                         %#ok<AGROW>
        e(end+1) = cylBendFSDT(R.ABD(P,P),K([2 1],[2 1]),2*S)/cylBend3D(C6y,t,2*S) - 1;                  %#ok<AGROW>
    end
end
rows(end+1,:) = rec('EE1 3-D matched transverse shear: FSDT cylindrical bending in x (side a / h) and y (b / h = 2 a / h) equals the 3-D strip, 8 laminates incl. [-30/30], a / h = 4, 10, 20 (max |relative error|)',0, ...
    max(abs(e)),1e-8,'roadmap X92');
end

function rows = ee2(rows,Mp)
% EE2 / EE3 Pagano's rectangular cross-ply plate (3-D, paganoExact; held out: not used to fit), Navier FSDT centre deflection, b / a = 1, 3
e = zeros(0,3); lam = {[0 90 0],[0 90 90 0]};
for c = 1:2
    [R,L,C6,t] = eeLam(Mp,lam{c}); f = @(i,j) cellfun(@(C) C(i,j)/1e3,C6,'UniformOutput',false);
    lay = struct('t',num2cell(t),'C',cellfun(@(C) C(1:3,1:3)/1e3,C6,'UniformOutput',false),'G44',f(4,4),'G55',f(5,5),'G66',f(6,6));
    for ba = [1 3]
        for S = [4 10 20]
            w3 = paganoExact(lay,S,ba).w(0)/1e3;                                                        % E_T = 1 -> MPa
            e(end+1,:) = [S, navierBend(R.ABD,shearStiffness(R,L,'3d',[S S*ba]),S,S*ba)/w3 - 1, navierBend(R.ABD,shearStiffness(R,L,5/6),S,S*ba)/w3 - 1]; %#ok<AGROW>
        end
    end
end
rows(end+1,:) = rec('EE2 3-D matched shear on Pagano''s rectangular plate ([0/90/0], [0/90/90/0], b / a = 1 and 3, a / h = 4): Navier FSDT centre deflection within 2.5 % of 3-D (max |error|)',0, ...
    max(abs(e(e(:,1) == 4,2))),0.025,sprintf('roadmap X92, held out; 5/6 up to %.1f %%',100*max(abs(e(e(:,1) == 4,3)))));
rows(end+1,:) = rec('EE3 the same at a / h = 10 and 20: within 0.5 % of 3-D (max |error|)',0,max(abs(e(e(:,1) > 4,2))),0.005, ...
    sprintf('roadmap X92, held out; 5/6 up to %.1f %%',100*max(abs(e(e(:,1) > 4,3)))));
end

function rows = ee3(rows,Mp)
% EE4 / EE5 Savoia, Reddy 1992 Table 1: two-layer (-theta/theta), theta = 15, 30, 45, (a = b, S = 4), (a = b, S = 10), (b = 3a, S = 4);
% u3 = 100 E_T w / (q h S^4) at the centre. Their FSDT column (k = 5/6) checks the reading and the simply supported conditions.
r3 = [1.7059 1.7297 1.6887; 0.8027 0.8568 0.8250; 2.4903 3.4118 4.7596]; rF = [1.7638 1.7724 1.7403; 0.8073 0.8584 0.8284; 2.5974 3.4998 4.8540];
cs = [4 1; 10 1; 4 3]; th = [15 30 45]; eF = zeros(3); e3 = eF;
for c = 1:3
    for j = 1:3
        [R,L] = eeLam(Mp,[-th(j) th(j)]); S = cs(c,1); b = S*cs(c,2); u = @(K) 1e5*navierBend(R.ABD,K,S,b)/S^4;
        eF(c,j) = u(shearStiffness(R,L,5/6))/rF(c,j) - 1; e3(c,j) = u(shearStiffness(R,L,'3d',[S b]))/r3(c,j) - 1;
    end
end
rows(end+1,:) = rec('EE4 Savoia, Reddy 1992 Table 1 FSDT column (two-layer angle ply, 9 plates): our Navier FSDT with 5/6 reproduces the printed values (max |relative error|)',0, ...
    max(abs(eF(:))),2e-4,'roadmap X92: confirms the reading and the simply supported conditions (SS-2)');
rows(end+1,:) = rec('EE5 Savoia, Reddy 1992 Table 1 3-D column (two-layer angle ply, 9 plates): Navier FSDT with the 3-D matched shear factors within 2.5 % (max |error|)',0, ...
    max(abs(e3(:))),0.025,sprintf('roadmap X92, tolerance = the plan''s plate tolerance, prototype run before the row (not blind): %+.1f ... %+.1f %%',100*min(e3(:)),100*max(e3(:))));
end

function rows = ee4(rows,Mp)
% EE6 limits and inputs: one isotropic layer with nu = 0 tends to 5/6 G h for thin plates (shear alone; with nu > 0 the matched
% factor also takes the 3-D through-thickness normal stress, 0.939 x G h at nu = 0.3); [+-45]s is the same in x and y on a square
% plate; K scales with h at the same side / h; the rule needs the plate sides
Mi = isotropicMaterial('eeI',70,0,2700); L = makeLaminate(Mi,'eeI',0,1); R = cltAnalyze(Mi,L,zeros(6,1),0,defaultEnv());
k = shearStiffness(R,L,'3d',[100 100])./shearStiffness(R,L,5/6); [R4,L4] = eeLam(Mp,[45 -45 -45 45]); K4 = shearStiffness(R4,L4,'3d',[10 10]);
L2 = makeLaminate(Mp,'eeP',[45 -45 -45 45],0.5); R2 = cltAnalyze(Mp,L2,zeros(6,1),0,defaultEnv()); K2 = shearStiffness(R2,L2,'3d',[20 20]);   % h = 2, same side / h
try, shearStiffness(R,L,'3d'); ok = false; catch err, ok = strcmp(err.identifier,'shearStiffness:sides'); end
rows(end+1,:) = rec('EE6 3-D matched shear limits: isotropic layer (nu = 0) at side / h = 100 within 0.05 % of 5/6 G h, [45/-45]s square plate K11 = K22, K proportional to h at the same side / h, missing sides refused (1 = all)',1, ...
    double(abs(k(1,1) - 1) < 5e-4 && abs(k(2,2) - 1) < 5e-4 && abs(K4(1,1)/K4(2,2) - 1) < 1e-8 && norm(K2 - 2*K4) < 1e-8*norm(K2) && ok),0, ...
    sprintf('roadmap X92: K / (5/6 G h) = %.5f; restated before the commit: the plan said nu = 0.3 within 1 %% (wrong, 1.127: the 3-D normal stress)',k(1,1)));
end

function [R,L,C6,t] = eeLam(Mp,a)
n = numel(a); t = ones(1,n)/n; L = makeLaminate(Mp,'eeP',a,1/n); R = cltAnalyze(Mp,L,zeros(6,1),0,defaultEnv());
C6 = arrayfun(@paganoC6,a,'UniformOutput',false);
end
