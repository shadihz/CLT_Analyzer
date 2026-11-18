function [rows,ws] = v_BQ(rows)
% BQ. general meshes, left over from X58 (roadmap X59): published frequencies of a plate with a cutout on the free outline and the
% transient response on the general meshes. Lam, Hung, Chow 1989 (Applied Acoustics 28, 49-60; supplied): Omega = omega a^2 sqrt(rho h / D),
% Table 4 (Aksu and Ali 1976 finite differences, Lam modified Rayleigh-Ritz). Table 3 is not used (benchmarks/lam1989.source.txt).
% Tolerances fixed before the first run.
E = 1e4; nu = 0.3; rho = 2e-9; [ABD,As] = blIso(E,nu,1); D = E/(12*(1 - nu^2)); I = rho*[1 0 1/12]; z = zeros(0,6); a = 90; b = 80;
cL = blSS(a,b,'Simply supported (hard)'); cl = typeFlags('Clamped','v'); cL(1).dof = cl; cL(2).dof = cl;
PL = struct('a',a,'b',b,'ABD',ABD,'As',As,'cons',cL,'press',zeros(0,5),'pts',zeros(0,7),'ipatch',z,'lines',z,'NM',zeros(6,1),'stab',false, ...
    'analysis','modal','nmodes',4,'I',I,'outline',[0 0; a 0; a b; 0 b],'tri',[a/48 1],'cut',[1 a/3 b/3 2*a/3 2*b/3 0]);
gotO = 2*pi*plateSolveTri(PL).modal.f(:)'*a^2*sqrt(rho/D); aks = [33.22 53.01 61.91 91.87]; lam = [34.04 54.57 65.05 95.38];
rows(end+1,:) = rec('BQ1 Lam, Hung, Chow 1989 Table 4: C-SS-C-SS plate 9 x 8 with a free central cutout a/3 x b/3 (nu = 0.3), free outline with the cutout as a rectangle hole (MITC3+, h = a/48): the four lowest frequency parameters within 3 % of the nearer of Aksu and Lam (largest relative error; passed at once: no new solver code)',0, ...
    max(min(abs(gotO./aks - 1),abs(gotO./lam - 1))),0.03,sprintf('ours %s, Aksu %s, Lam %s',mat2str(round(gotO,2)),mat2str(aks),mat2str(lam)));
a = 100; q0 = 1e-3; ss = blSS(a,a,'Simply supported (hard)'); sq = [0 0; a 0; a a; 0 a];
tr0 = struct('hist','step','td',0,'T',0,'dt',0,'zeta',0,'probe',[a/2 a/2]);
P = struct('a',a,'b',a,'nx',8,'ny',8,'ABD',ABD,'As',As,'cons',ss,'press',[q0 0 0 a a],'pts',zeros(0,7),'ipatch',z,'lines',z,'NM',zeros(6,1),'stab',false,'analysis','transient','trans',tr0,'I',I);
PS = P; PS.corners = sq; PS.map = [8 8]; Rs = plateSolve(P); Rk = plateSolveSkew(PS);
okF = isfield(Rk,'trans') && numel(Rk.trans.Uhist) == numel(Rk.trans.ts) && numel(Rk.sumReact) == 3 && Rk.quad;
eT = 2; if okF && numel(Rk.trans.wp) == numel(Rs.trans.wp), eT = max(abs(Rk.trans.wp - Rs.trans.wp))/max(abs(Rs.trans.wp))/1e-9; end
rows(end+1,:) = rec('BQ2 transient response on the four-sided plate (a rectangle given by its corners, 8 x 8, 4-node, step load): the history of the centre deflection equals that of plateSolve, the result keeps the saved states for playback and the force reactions (largest difference / 1e-9 of the peak; 2 if a field is missing)',0, ...
    eT,1,sprintf('peak %.5g mm on the grid',max(abs(Rs.trans.wp))));
PT = P; PT.outline = sq; PT.tri = [a/16 1]; PT.cut = z; PT.trans.probe = []; PM = PT; PM.analysis = 'modal'; PM.nmodes = 1; f1 = plateSolveTri(PM).modal.f(1);   % empty probe: the default point, as the GUI sends it
eB = 3; tB = 'no transient result';
try
    RT = plateSolveTri(PT); t = RT.trans;
    eB = max([abs(t.wpeak/(2*t.wst) - 1)/0.03, abs(t.tpeak/(t.T1/2) - (2*round((t.tpeak/(t.T1/2) - 1)/2) + 1))/0.10, abs(t.T1*f1 - 1)/1e-6]);
    tB = sprintf('peak %.5g mm, static %.5g mm (ratio %.4f), t peak %.4g s, T1 %.4g s (modal %.4g s)',t.wpeak,t.wst,t.wpeak/t.wst,t.tpeak,t.T1,1/f1);
catch ME, tB = ME.identifier;
end
rows(end+1,:) = rec('BQ3 free outline (square, h = a/16, MITC3+), undamped step load, probe left empty (the default centre, as the GUI sends it): the peak centre deflection is twice the static one within 3 %, reached at an odd multiple of half the first period within 10 % (undamped: the maximum repeats, higher modes decide which), and that period is the one of the natural frequency analysis (largest error / allowance; 3 if no transient result)',0,eB,1,tB);
PH = P; PH.a = 200; PH.b = 200; PH.cons = blSS(200,200,'Simply supported (hard)'); PH.press = [q0 0 0 200 200]; PH.cut = [2 100 100 25 0 0]; PH.map = [8 8 6 1]; PH.order = 9;
PH.trans = struct('hist','halfsine','td',2e-3,'T',6e-3,'dt',0,'zeta',0.02,'probe',[50 100]); eH = 2;
try
    RH = plateSolveHole(PH); [~,np] = min((RH.X - 50).^2 + (RH.Y - 100).^2); wE = plateAtStep(RH,RH.trans.ts(end)).w(np);
    eH = abs(wE - RH.trans.wp(end))/max(abs(RH.trans.wp)) + ~(isequal(RH.hole,[100 100 25]) && all(isfinite(RH.trans.wp)));
catch ME, disp(ME.message)
end
rows(end+1,:) = rec('BQ4 exact hole mesh (9-node O-grid), damped half-sine pulse, probe beside the hole: the last saved state played back by plateAtStep gives the stored probe deflection, the hole stays in the result (relative difference; 1 if a check fails, 2 if no result)',0,eH,1e-12,'roadmap X59');
okR = 0; try, plateSolveTri(rmfield(PT,'I')); catch ME, okR = okR + strcmp(ME.identifier,'plateEigQ:inertia'); end
try, RQ5 = plateSolveSkew(setfield(PS,'nlin',struct('on',true,'steps',2,'tol',1e-6,'maxit',30))); okR = okR + isfield(RQ5,'trans'); catch, end %#ok<SFLD>
rows(end+1,:) = rec('BQ5 the transient analysis on a general mesh refuses a missing mass per area with its message and runs with large deflection (first: refused; roadmap X60, group BU) (cases)',2,okR,0,'roadmap X59, X60');
% V-notches on the free outline. Pilkey and Pilkey, Peterson's Stress Concentration Factors, 3rd ed. 2008 (supplied): Chart 2.4 (opposite
% U notches in tension, Ktn on the net section: the semicircular notch, Isida 1953 / Ling 1968) and Chart 2.7 (opposite V notches, Appl and
% Koerner 1969): half model of the bar H = 100, symmetry at y = H/2, 2t/H = 0.398, root radius 0.995 t (benchmarks/peterson.source.txt)
a = 200; b = 50; t = 19.9; r = 0.995*t; q = 10; xH = 2*t/(2*b);
Ktu = [3.065 -3.472 1.009 0.405]*xH.^(0:3)'; al = 120; Kt120 = (5.294 - 0.1225*al + 0.000523*al^2) + (-5.0002 + 0.1171*al - 0.000434*al^2)*sqrt(Ktu) + (1.423 - 0.01197*al - 0.000004*al^2)*Ktu;
cN = struct('x1',{0,0,a},'y1',{0,b,0},'x2',{0,a,a},'y2',{b,b,b},'dof',{[1 0 1 1 1],[0 1 1 1 1],[0 0 1 1 1]},'row',{1,2,3});
out = [0 0; a 0; a b; 0 b]; gotK = NaN(1,3); exK = [Ktu Ktu Kt120]; als = [0 60 120];
for k = 1:3
    try
        mN = plateTriOutlineMesh(out,[3 a/2 t als(k) r 1],[r/10 1]);
        RN = plateSolveQ(struct('mesh',mN,'ABD',ABD,'As',As,'cons',cN,'press',zeros(0,5),'pts',blEdgeForces(mN,q),'lines',z,'ipatch',z,'NM',zeros(6,1),'stab',false));
        [~,~,SN] = plateErrorQ(struct('ABD',ABD),RN); [~,it] = min(hypot(mN.X(:,1) - a/2,mN.X(:,2) - t)); gotK(k) = SN.rN(it,1)/(q*b/(b - t));
    catch ME, disp(ME.message)
    end
end
mQ = plateNotchMesh(a,b,a/2,t,60,r,24,32,48,5); RQ = plateSolveQ(struct('mesh',mQ,'ABD',ABD,'As',As,'cons',cN,'press',zeros(0,5),'pts',blEdgeForces(mQ,q),'lines',z,'ipatch',z,'NM',zeros(6,1),'stab',false));
[~,~,SQ] = plateErrorQ(struct('ABD',ABD),RQ); KQ = max(plateRimStress(RQ,struct('Nx',SQ.r(:,1),'Ny',SQ.r(:,2),'Nxy',SQ.r(:,3))))/(q*b/(b - t));
rows(end+1,:) = rec('BQ6 Peterson Charts 2.4 and 2.7: bar in tension with opposite notches (2t/H = 0.398, root radius 0.995 t), free outline with a V-notch (half model, MITC3+, h = r/10): Kt on the net section from the smoothed (patch recovery) Nx at the notch root within 5 % for 0 deg (semicircular notch, Isida / Ling), 60 deg (Kta = Ktu) and 120 deg (Chart 2.7); and at 60 deg within 2 % of the exact notch mesh (rim stress) (largest error / allowance; NaN if refused)',0, ...
    max(max(abs(gotK./exK - 1))/0.05,abs(gotK(2)/KQ - 1)/0.02),1,sprintf('ours %s against %s; exact notch mesh %.4f',mat2str(round(gotK,3)),mat2str(round(exK,3)),KQ));
okG = 0; eA = NaN;
try
    g1 = plateNotchOutline(a,2*b,a/3,t,60,r,1); g2 = plateNotchOutline(a,2*b,2*a/3,2*b - t,90,0,3); mG = plateTriOutlineMesh([0 0; a 0; a 2*b; 0 2*b],[3 a/3 t 60 r 1; 3 2*a/3 2*b - t 90 0 3],[5 1]);
    eA = abs(sum(mG.area)/(2*a*b - polyarea(g1.poly(:,1),g1.poly(:,2)) - polyarea(g2.poly(:,1),g2.poly(:,2))) - 1);
    okG = any(all(abs(mG.X - g1.tip) < 1e-9,2)) && any(all(abs(mG.X - g2.tip) < 1e-9,2));
catch ME, disp(ME.message)
end
okL = false; try, plateTriOutlineMesh([0 0; a 0; a b; a/2 b; a/2 2*b; 0 2*b],[3 3*a/4 2*b - 10 60 2 3],[5 1]); catch ME, okL = strcmp(ME.identifier,'plateSolveTri:notch'); end
rows(end+1,:) = rec('BQ7 two V-notches on opposite edges of a free outline (one rounded, one sharp): the mesh area is the plate area less the two notch areas, both notch roots are nodes, and a notch on an edge of the bounding box that is not an edge of the outline is refused (relative area error; 1 if a check fails)',0, ...
    eA + ~(okG && okL),1e-9,'roadmap X59');
ws = struct();
end
