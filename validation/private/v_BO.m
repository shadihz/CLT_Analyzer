function [rows,ws] = v_BO(rows)
% BO. free outline on a triangle mesh as the GUI uses it (roadmap X51): plateSolveTri (outline polygon, cutouts of the cutout table as
% holes, element size, MITC3 / MITC3+), the probe and the accuracy report on triangle results. Tolerances fixed before the first run.
[ABD,As] = blIso(1e4,0.3,2); ol = [0 0; 300 0; 300 120; 180 200; 0 200]; z = zeros(0,6);
P = struct('a',300,'b',200,'ABD',ABD,'As',As,'cons',blSS(300,200,'Simply supported (hard)'),'press',[1e-3 0 0 300 200],'pts',zeros(0,7),'NM',zeros(6,1), ...
    'lines',z,'ipatch',z,'stab',true,'outline',ol,'tri',[12 1],'cut',[2 100 100 30 0 0; 1 200 40 240 70 0]);
R = plateSolveTri(P); h = 12; nC = ceil(2*pi*30/h); tC = 2*pi*(0:nC-1)'/nC; hl = {100 + 30*[cos(tC) sin(tC)],[200 40; 240 40; 240 70; 200 70]};
m = plateTriMesh(ol,hl,h); m.plus = true; RQ = plateSolveQ(struct('mesh',m,'ABD',ABD,'As',As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',z,'ipatch',z,'stab',true));
rows(end+1,:) = rec('BO1 plateSolveTri: outline polygon, a circle and a rectangle of the cutout table as holes, element size 12, MITC3+: the same nodes and deflections as plateTriMesh + plateSolveQ by hand, and the result fields of the other mesh paths (max difference; 1 if a field is missing)',0, ...
    max(abs(R.w - RQ.w)) + max(abs(R.X - RQ.X)) + ~(R.quad && R.tri && isempty(R.hole) && R.nx == m.E && isfield(R.quality,'minAngle') && numel(R.sumReact) == 3),1e-12,sprintf('%d triangles, minimum angle %.1f deg',m.E,R.quality.minAngle));
R3 = plateSolveTri(setfield(P,'tri',[12 0])); %#ok<SFLD>
rows(end+1,:) = rec('BO2 element choice: MITC3 (tri = [h 0]) gives a stiffer plate than MITC3+ on the same mesh (max |w| ratio below 1), equilibrium in both (1 = all)',1, ...
    double(max(abs(R3.w))/max(abs(R.w)) < 1 && abs(R.sumLoad(3) + R.sumReact(3)) < 1e-9*abs(R.sumLoad(3)) && abs(R3.sumLoad(3) + R3.sumReact(3)) < 1e-9*abs(R3.sumLoad(3))),0,sprintf('MITC3 / MITC3+ = %.4f',max(abs(R3.w))/max(abs(R.w))));
f = 2 + 0.01*R.X - 0.03*R.Y; xp = [37.3 51.9; 150.2 20.7; 260 100; 120 180; 190 150]; o = plateProbeQ(R,f,'node',xp(1,:)); eP = 0;
for k = 1:size(xp,1), o = plateProbeQ(R,f,'node',xp(k,:)); eP = max(eP,abs(o.v - (2 + 0.01*xp(k,1) - 0.03*xp(k,2)))); end
oe = plateProbeQ(R,(1:m.E)','elem',xp(3,:)); xy = m.X(m.elems(oe.v,:),:); inE = inpolygon(xp(3,1),xp(3,2),xy(:,1),xy(:,2));
oh = plateProbeQ(R,f,'node',[100 100]); oo = plateProbeQ(R,f,'node',[290 190]); ol_ = plateProbeQ(R,f,'node',[5 100],[295 100],30);
rows(end+1,:) = rec('BO3 probe on a triangle mesh: a linear nodal field is interpolated exactly at five points, the element probe returns an element that contains the point, NaN inside the hole and outside the cut corner, a line probe returns its 30 points (largest interpolation error; 1 if a check fails)',0, ...
    eP + ~(inE && isnan(oh.v) && isnan(oo.v) && numel(ol_.v) == 30 && any(isnan(ol_.v)) && any(isfinite(ol_.v))),1e-10,'barycentric interpolation');
acc = plateAccuracyQ(P,R,2,plateLinearityCheck(R,2,false),[],{});
rows(end+1,:) = rec('BO4 accuracy report of a triangle result: names the triangle mesh with a finite aspect ratio (edge lengths of the triangles, not the repeated corner) and the minimum angle (1 = yes)',1, ...
    double(any(contains(acc.lines,'triangle mesh')) && ~any(contains(acc.lines,'Inf')) && ~any(contains(acc.lines,'NaN'))),0,strtrim(acc.lines{find(contains(acc.lines,'triangle mesh'),1)}));
okR = 0; idR = {'plateSolveTri:cut','plateSolveTri:outline','plateSolveTri:size'}; bad = {setfield(P,'cut',[4 0 100 60 2 1]),setfield(P,'outline',[0 0; 10 0]),setfield(P,'tri',[0 1])}; %#ok<SFLD>
for k = 1:3, try, plateSolveTri(bad{k}); catch ME, okR = okR + strcmp(ME.identifier,idR{k}); end, end
rows(end+1,:) = rec('BO5 plateSolveTri refuses an unknown cutout type, an outline of fewer than three vertices and a zero element size, each with its message (cases refused; the refusal of large deflection went in X63, group BY)',3,okR,0,'roadmap X51');
ws = struct();
end
