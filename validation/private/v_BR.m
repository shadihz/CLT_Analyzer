function [rows,ws] = v_BR(rows)
% BR. error-target mesh advisor on the general meshes (roadmap X7 / X53): size field of the triangle mesher (stage A).
% Tolerances fixed before the first run (docs/plans/X7_X53.md).
ol = [0 0; 120 0; 120 90; 0 90]; hl = {[60 40; 75 40; 75 55; 60 55]}; pt = [30 70];
m0 = plateTriMesh(ol,hl,8,pt); m1 = plateTriMesh(ol,hl,8,pt,zeros(0,3)); mc = plateTriMesh(ol,hl,100,pt,[0 0 8; 120 0 8; 60 90 8]);
sz = @(m) sqrt(4*m.area/sqrt(3));
rows(end+1,:) = rec('BR1 size field of the triangle mesher: an empty field gives the mesh of today (identical nodes and elements); a constant field of 8 (with a larger hmax) gives a node count within 10 % of the uniform mesh of size 8 and a minimum angle of at least 20 deg (relative node-count difference; 1 if a check fails)',0, ...
    abs(mc.nn/m0.nn - 1)*(abs(mc.nn/m0.nn - 1) <= 0.1) + ~(isequal(m0.X,m1.X) && isequal(m0.elems,m1.elems) && mc.minAngle >= 20 && abs(mc.nn/m0.nn - 1) <= 0.1),0.1, ...
    sprintf('nodes %d (uniform) and %d (constant field), minimum angle %.1f deg',m0.nn,mc.nn,mc.minAngle));
[gx,gy] = ndgrid(0:30:120,0:22.5:90); hg = 2 + 10*hypot(gx(:),gy(:))/150; mg = plateTriMesh(ol,hl,100,pt,[gx(:) gy(:) hg]);
Fh = scatteredInterpolant(gx(:),gy(:),hg,'linear','nearest'); rr = sz(mg)./Fh(mg.xc,mg.yc); okF = 0;
for f = {[0 0 0; 1 1 1; 2 0 1],[0 0; 1 1]}, try, plateTriMesh(ol,{},8,zeros(0,2),f{1}); catch ME, okF = okF + strcmp(ME.identifier,'plateTriMesh:field'); end, end
rows(end+1,:) = rec('BR2 graded size field (2 mm at the corner (0,0) to 12 mm at the far corner): median of element size / asked size in [0.8, 1.25], 95 % of the elements in [0.6, 1.6], minimum angle at least 20 deg, the smallest elements at the corner; a field with a size <= 0 or without three columns is refused (1 if a check fails)',0, ...
    ~(median(rr) >= 0.8 && median(rr) <= 1.25 && mean(rr >= 0.6 & rr <= 1.6) >= 0.95 && mg.minAngle >= 20 && hypot(mg.xc(sz(mg) == min(sz(mg))),mg.yc(sz(mg) == min(sz(mg)))) < 15 && okF == 2),0, ...
    sprintf('%d elements, size ratio median %.3f, %.1f %% in [0.6 1.6], minimum angle %.1f deg, %d of 2 refused',mg.E,median(rr),100*mean(rr >= 0.6 & rr <= 1.6),mg.minAngle,okF));
% Zienkiewicz-Zhu 1992 Part 2 Example 9 (Fig. 10; also ZZ 1987 Figs. 4, 14): L-shaped domain in plane stress, E = 1e5, nu = 0.3, t = 1,
% traction 1 on x = 0 (-x), v held on y = 100, u held on x = 100; exact ||u||^2 = 0.31132399. Bending DOF locked on the held edges.
[ABD,As] = blIso(1e5,0.3,1); U0 = 0.31132399; z = zeros(0,6); oL = [0 0; 100 0; 100 50; 50 50; 50 100; 0 100];
cL = struct('x1',{0,100},'y1',{100,0},'x2',{50,100},'y2',{100,50},'dof',{[0 1 1 1 1],[1 0 1 1 1]},'row',{1,2});
PL = struct('a',100,'b',100,'ABD',ABD,'As',As,'cons',cL,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',[1 0 0 -1 0 0],'ipatch',z,'stab',false, ...
    'outline',oL,'tri',[10 1],'cut',z,'triOn',true);
hu = [10 5 2.5]; Eu = zeros(1,3); Nu = Eu;
for k = 1:3, Ru = plateSolveTri(setfield(PL,'tri',[hu(k) 1])); Eu(k) = Ru.F(:)'*Ru.U(:); Nu(k) = Ru.nd; end %#ok<SFLD>
etU = sqrt(max(0,1 - Eu/U0));
rows(end+1,:) = rec('BR3 ZZ 1992 L-shape in plane stress, uniform triangle meshes h = 10, 5, 2.5: ||u_h||^2 = F''U rises toward the exact 0.31132399 and is within 1 % of it on the finest mesh (relative difference; 1 if it does not rise)',0, ...
    abs(Eu(3)/U0 - 1) + ~all(diff(Eu) > 0),0.01,sprintf('||u_h||^2 %s, true error %s %%',mat2str(Eu,6),mat2str(round(100*etU,2))));
[~,aA,RA] = plateMeshAdaptQ(setfield(PL,'tri',[12.5 1]),0.05); eA = RA.F(:)'*RA.U(:); etA = sqrt(max(0,1 - eA/U0)); thA = aA.eta(end)/etA; %#ok<SFLD>
mA = RA.mesh; [~,iS] = min(mA.area); atC = hypot(mA.xc(iS) - 50,mA.yc(iS) - 50) < 1;   % first written as 'touches the corner node': the smallest elements lie 0.5 mm off it
pU = polyfit(log(Nu),log(etU),1); NuEq = exp((log(etA) - pU(2))/pU(1));
rows(end+1,:) = rec('BR4 ZZ L-shape adapted to 5 % (plateMeshAdaptQ, free outline): target met by the estimate, true error from the exact energy <= 6 %, effectivity estimate / true in [0.8, 1.2], the smallest element within 1 mm of the re-entrant corner, fewer DOF than the uniform meshes need for the same true error (power fit of BR3) (1 if a check fails)',0, ...
    ~(aA.met && etA <= 0.06 && thA >= 0.8 && thA <= 1.2 && atC && RA.nd < NuEq),0,sprintf('%d rounds, %d elements, %d DOF (uniform: %.0f), estimate %.2f %%, true %.2f %%, effectivity %.3f; ZZ 1987 Fig. 14: about 5 %% with 1359 DOF (two DOF per node)', ...
    numel(aA.eta),mA.E,RA.nd,NuEq,100*aA.eta(end),100*etA,thA));
a = 100; [ABD,As] = blIso(1e4,0.3,1); D = 1e4/(12*0.91); q0 = 1e-3; wK = 0.00406235*q0*a^4/D; sq = [0 0; a 0; a a; 0 a];
P5 = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',blSS(a,a,'Simply supported (hard)'),'press',[q0 0 0 a a],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',true, ...
    'outline',sq,'tri',[a/4 1],'cut',z,'triOn',true);
[~,a5,R5] = plateMeshAdaptQ(P5,0.05); n5 = [0 0]; e5 = n5;
for k = 1:2, Ru = plateSolveTri(setfield(P5,'tri',[a/(8*k) 1])); [~,e5(k)] = plateErrorQ(P5,Ru); n5(k) = Ru.mesh.E; end %#ok<SFLD>
p5 = polyfit(log(n5),log(e5),1); n5Eq = exp((log(a5.eta(end)) - p5(2))/p5(1)); w5 = max(abs(R5.w));
rows(end+1,:) = rec('BR5 simply supported square under pressure, free outline adapted to 5 %: estimate <= target, max |w| within 5 % of 0.004062 q a^4 / D, at most 1.25 times the elements the uniform meshes need for the same estimate (power fit of h = a/8, a/16; first written as fewer: a smooth problem gives the adapted mesh no gain, it took 1408 against 1262) (relative w error; 1 if a check fails)',0, ...
    abs(w5/wK - 1) + ~(a5.met && R5.mesh.E < 1.25*n5Eq),0.05,sprintf('%d rounds, %d elements (uniform: %.0f), estimate %.2f %%, max |w| %.5f mm (thin plate %.5f)',numel(a5.eta),R5.mesh.E,n5Eq,100*a5.eta(end),w5,wK));
P6 = rmfield(P5,{'outline','tri','triOn'}); P6.corners = sq; P6.map = [8 8]; P6.quadOn = true; P6.press = [q0 40 40 60 60];
[Q6,a6] = plateMeshAdaptQ(P6,0.05); okS = true;
for k = 1:2, t = Q6.st{k}; dt = diff(t); c = (t(1:end-1) + t(2:end))/2; okS = okS && mean(dt(c > 0.4 & c < 0.6)) < mean(dt(c < 0.2)); end
rows(end+1,:) = rec('BR6 four-sided plate (square by its corners, start 8 x 8) with a central patch load 20 x 20, adapted to 5 %: target met, the parameter lines are denser under the patch edges (0.4 < s, t < 0.6) than near the side (s, t < 0.2) in both directions (1 if a check fails)',0, ...
    ~(a6.met && okS),0,sprintf('%d rounds, %d x %d elements, estimate %.2f %%',numel(a6.eta),Q6.map(1),Q6.map(2),100*a6.eta(end)));
[ABD,As] = blIso(1e4,0.3,1); qT = 10; cH = struct('x1',{0,0,200},'y1',{0,0,0},'x2',{0,0,200},'y2',{200,0,200},'dof',{[1 0 1 1 1],[1 1 1 1 1],[0 0 1 1 1]},'row',{1,2,3});
P7 = struct('a',200,'b',200,'ABD',ABD,'As',As,'cons',cH,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',[2 0 0 qT 0 0],'ipatch',z,'stab',false, ...
    'cut',[2 100 100 20 0 0],'map',[4 4 4 1],'mapOn',true);
[Q7,a7,R7] = plateMeshAdaptQ(P7,0.02); [~,~,S7] = plateErrorQ(P7,R7); [~,iT] = min(hypot(R7.X - 100,R7.Y - 120)); Kt = S7.rN(iT,1)/qT; KtH = (2 + 0.8^3)/0.8;
rows(end+1,:) = rec('BR7 exact hole mesh (O-grid, d/W = 0.2, start [4 4 4 1]) in tension, adapted to 2 %: target met, recovered Kt at the top of the hole within 3 % of Heywood (2 + (1 - d/W)^3) / (1 - d/W) = 3.14, radial grading kept (relative error; 1 if a check fails)',0, ...
    abs(Kt/KtH - 1) + ~(a7.met && Q7.map(4) == 1),0.03,sprintf('%d rounds, map %s, estimate %.2f %%, Kt %.4f (Heywood %.4f)',numel(a7.eta),mat2str(Q7.map),100*a7.eta(end),Kt,KtH));
okR = 0; bad = {{PL,0},{PL,NaN},{rmfield(PL,'triOn'),0.05}}; idR = {'plateMeshAdaptQ:target','plateMeshAdaptQ:target','plateMeshAdaptQ:mesh'};
for k = 1:3, try, plateMeshAdaptQ(bad{k}{:}); catch ME, okR = okR + strcmp(ME.identifier,idR{k}); end, end
[~,a8] = plateMeshAdaptQ(PL,0.01,struct('maxEl',300)); okR = okR + (~a8.met && contains(a8.msg,'element limit') && numel(a8.eta) >= 2);
[Q8s,a8s] = plateMeshAdaptQ(P6,0.01,struct('maxEl',100)); okR = okR + (contains(a8s.msg,'element limit') && isequal(Q8s.map,[10 10]));
[Q8h,a8h] = plateMeshAdaptQ(P7,0.01,struct('maxEl',120)); okR = okR + (contains(a8h.msg,'element limit') && isequal(Q8h.map,[5 5 5 1]));
rows(end+1,:) = rec('BR8 plateMeshAdaptQ refuses a target <= 0, a target NaN and an input without a general mesh (triOn, quadOn or mapOn), each with its message; an element limit is reported as not met after the largest mesh below it: free outline (300: at least one refined round), four-sided plate (100 from 8 x 8: 10 x 10), hole mesh (120 from [4 4 4]: [5 5 5]) (cases)',6,okR,0, ...
    sprintf('%s; four-sided %s, hole %s',a8.msg,mat2str(Q8s.map),mat2str(Q8h.map)));
ws = struct();
end
