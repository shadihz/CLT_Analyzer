function [rows,ws] = v_BS(rows)
% BS. X7 / X53 leftovers (roadmap X61): transverse shear in the error estimate, the plate-bending checks of Zienkiewicz and Zhu 1989
% (IJNME 28, 2839-2853; supplied), the boundary layer of Arnold and Falk 1990 (SIAM J. Math. Anal. 21, 281-312; supplied).
% Tolerances fixed before the first run (docs/plans/X61.md).
a = 100; [ABD,As] = blIso(1e4,0.3,1); z = zeros(0,6); sq = [0 0; a 0; a a; 0 a]; ss = blSS(a,a,'Simply supported (hard)');
mT = plateTriMesh(sq,{},25); mP = mT; mP.plus = true; [X4,Q4] = blGrid(a,a,4,4); m4 = plateQuadMesh(X4,Q4); m9 = plateQuad9(plateQuadMesh(X4,Q4));
ms = {mT,m4,m9}; c = 1e-3; eB = 0; eQ = 0;   % MITC3+ not here: its condensed bubble takes up the shear of a tilt (first written with it)
for k = 1:3
    R = plateSolveQ(struct('mesh',ms{k},'ABD',ABD,'As',As,'cons',ss,'press',[1e-3 0 0 a a])); U = zeros(size(R.U)); U(3:5:end) = c*ms{k}.X(:,1);   % tilt w = c x, no rotation
    R.U = U; [eta,~,S] = plateErrorQ(struct('ABD',ABD,'As',As),R); eB = max(eB,max(eta)); eQ = max(eQ,max(max(abs(S.r(:,7:8) - [As(1,1)*c 0]))));
end
rows(end+1,:) = rec('BS1 transverse shear in plateErrorQ: a tilt w = c x without rotation (constant shear strain c, no curvature) gives the element shear forces As [c; 0] on MITC3, 4-node and 9-node meshes and an estimated error of zero (largest shear-force difference + largest element error)',0, ...
    eQ + eB,1e-9,sprintf('shear %.3g, error %.3g',eQ,eB));
[ABD,As] = blIso(1e4,0.3,10); D = 1e4*1000/(12*0.91); [qx,~] = blNavierQ(a,1e-3,D,99); mQ = plateTriMesh(sq,{},a/16); eR = [0 0];
for k = 1:2
    mQ.plus = k == 2; R = plateSolveQ(struct('mesh',mQ,'ABD',ABD,'As',As,'cons',ss,'press',[1e-3 0 0 a a],'stab',true)); [~,~,S] = plateErrorQ(struct('ABD',ABD,'As',As),R);
    qe = qx(mQ.xc,mQ.yc); eR(k) = sqrt(mean((S.r(:,7) - qe).^2))/max(abs(qe));
end
rows(end+1,:) = rec('BS1b element shear forces of MITC3 and MITC3+ (condensed bubble recovered) on a thick simply supported plate (a/t = 10, hard, triangles a/16) against the exact Qx (Navier; equal to Kirchhoff for hard simple supports): RMS error / max |Qx| at the element centres below 10 % (larger of the two)',0, ...
    max(eR),0.1,sprintf('MITC3 %.4f, MITC3+ %.4f',eR(1),eR(2)));
[ABD,As] = blIso(1e4,0.3,10); PT = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',ss,'press',[1e-3 0 0 a a],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',true,'outline',sq,'cut',z);
eS = [0 0]; eN = eS;
for k = 1:2
    R = plateSolveTri(setfield(PT,'tri',[a/(8*k) 1])); [~,eS(k)] = plateErrorQ(PT,R); [~,eN(k)] = plateErrorQ(rmfield(PT,'As'),R); %#ok<SFLD>
end
rows(end+1,:) = rec('BS2 thick simply supported plate (a/t = 10, hard), triangles a/8 and a/16: the estimate with transverse shear is larger than without on both meshes, and it falls about with the element size (ratio between 1.6 and 2.4) (ratio; 0 if a check fails)',2, ...
    (eS(1)/eS(2))*all(eS > eN),0.4,sprintf('with shear %s, bending only %s',mat2str(round(100*eS,2)),mat2str(round(100*eN,2))));
% Zienkiewicz-Zhu 1989 Figs. 2-4: uniformly loaded square plate, a/t = 100, nu = 0.3, adapted to 3 % (here the full plate, MITC3+)
[ABD,As] = blIso(1e4,0.3,1); Db = ABD(4:6,4:6); D = Db(1,1); q0 = 1e-3; [kx,ky,kxy] = blNavierKappa(a,q0,D,99); [qx,qy] = blNavierQ(a,q0,D,99);
P3 = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',ss,'press',[q0 0 0 a a],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',true, ...
    'outline',sq,'tri',[a/4 1],'cut',z,'triOn',true);
[~,a3,R3] = plateMeshAdaptQ(P3,0.03); m3 = R3.mesh; [~,~,S3] = plateErrorQ(P3,R3); gp = [1/6 1/6; 2/3 1/6; 1/6 2/3]; e2 = 0; u2 = 0;
for g = 1:3                                       % exact fields at the 3 points of each triangle (degree 2), the element value constant
    N = [1 - sum(gp(g,:)) gp(g,:)]; xg = N(1)*m3.X(m3.elems(:,1),:) + N(2)*m3.X(m3.elems(:,2),:) + N(3)*m3.X(m3.elems(:,3),:);
    Me = [kx(xg(:,1),xg(:,2)) ky(xg(:,1),xg(:,2)) kxy(xg(:,1),xg(:,2))]*Db; Qe = [qx(xg(:,1),xg(:,2)) qy(xg(:,1),xg(:,2))];
    dM = S3.r(:,4:6) - Me; dQ = S3.r(:,7:8) - Qe;
    e2 = e2 + sum(m3.area/3.*(sum((dM/Db).*dM,2) + sum((dQ/As).*dQ,2))); u2 = u2 + sum(m3.area/3.*(sum((Me/Db).*Me,2) + sum((Qe/As).*Qe,2)));
end
et3 = sqrt(e2/u2); th3 = a3.eta(end)/et3;
rows(end+1,:) = rec('BS3 ZZ 1989 Fig. 3: hard simply supported square (a/t = 100) adapted to 3 % on the free outline: target met, effectivity on the final mesh in [0.8, 1.2] (ZZ: 0.97) with the true error from the exact moments and shear forces (Navier) integrated over every triangle, true error <= 3.5 % (1 if a check fails)',0, ...
    ~(a3.met && th3 >= 0.8 && th3 <= 1.2 && et3 <= 0.035),0,sprintf('%d rounds, %d elements, estimate %.2f %%, true %.2f %%, effectivity %.3f (ZZ: 148 six-node elements, 2.99 %%, 0.97)',numel(a3.eta),m3.E,100*a3.eta(end),100*et3,th3));
[~,a4,R4] = plateMeshAdaptQ(setfield(P3,'cons',blSS(a,a,'Pinned / soft SS (w only)')),0.03); m4 = R4.mesh; %#ok<SFLD>
h4 = sqrt(4*m4.area/sqrt(3)); dB = min([m4.xc a - m4.xc m4.yc a - m4.yc],[],2); rB = median(h4(dB < 1))/median(h4);   % t = 1: the layer width (Arnold-Falk)
rows(end+1,:) = rec('BS4 ZZ 1989 Fig. 4 / Arnold-Falk 1990: soft simple support (w only), same plate and target: at least twice the elements of the hard support (ZZ: 710 against 148), and the elements within t of the supports (the boundary layer width of Arnold and Falk) have a median size at most 1/3 of the median of all (1 if a check fails)',0, ...
    ~(m4.E >= 2*m3.E && rB <= 1/3),0,sprintf('soft %d elements (%d rounds, %s), hard %d; size within t / median %.3f',m4.E,numel(a4.eta),a4.msg,m3.E,rB));
[~,a5,R5] = plateMeshAdaptQ(setfield(P3,'cons',blSS(a,a,'Clamped')),0.03); w5 = max(abs(R5.w))/(0.0012653*q0*a^4/D); %#ok<SFLD>
rows(end+1,:) = rec('BS5 ZZ 1989 Fig. 2: clamped square (a/t = 100) adapted to 3 %: target met and max |w| within 1 % of the thin-plate value 0.0012653 q a^4 / D (effectivity not checked: no closed-form field) (relative w error; 1 if not met)',0, ...
    abs(w5 - 1) + ~a5.met,0.01,sprintf('%d rounds, %d elements, estimate %.2f %%, w / thin plate %.4f (ZZ: 348 six-node elements, 2.90 %%)',numel(a5.eta),R5.mesh.E,100*a5.eta(end),w5));
pc = @(x,y) struct('x1',x,'y1',y,'x2',x,'y2',y,'dof',logical([0 0 1 0 0]),'row',9);
P6 = rmfield(P3,{'outline','tri','triOn'}); P6.corners = sq; P6.map = [8 8]; P6.quadOn = true;
cH = struct('x1',{0,0,200},'y1',{0,0,0},'x2',{0,0,200},'y2',{200,0,200},'dof',{[1 0 1 1 1],[1 1 1 1 1],[0 0 1 1 1]},'row',{1,2,3});
P7 = struct('a',200,'b',200,'ABD',ABD,'As',As,'cons',cH,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',[2 0 0 10 0 0],'ipatch',z,'stab',false, ...
    'cut',[2 100 100 20 0 0],'map',[4 4 4 1],'mapOn',true);
okP = 0; try, plateMeshAdaptQ(setfield(P7,'cons',[P7.cons pc(50,150)]),0.05); catch ME, okP = strcmp(ME.identifier,'plateMeshAdaptQ:point'); end %#ok<SFLD>
try, [~,a6i,R6i] = plateMeshAdaptQ(setfield(P6,'cons',[P6.cons pc(37,61)]),0.5); okP = okP + (a6i.met && min(hypot(R6i.X - 37,R6i.Y - 61)) < 1e-9); catch, end %#ok<SFLD>   % X62: lines through the point (first: refused)
[~,a6c] = plateMeshAdaptQ(setfield(P6,'cons',[P6.cons pc(a,a)]),0.05); %#ok<SFLD>
Pk = P6; Pk.corners = [0 0; a 0; 1.3*a a; 0.3*a a]; Ck = Pk.corners; Pk.cons = [struct('x1',num2cell(Ck(:,1)'),'y1',num2cell(Ck(:,2)'),'x2',num2cell(Ck([2 3 4 1],1)'),'y2',num2cell(Ck([2 3 4 1],2)'),'dof',logical([0 0 1 0 0]),'row',{1,2,3,4}) pc(1.3*a,a)]; [~,a6k] = plateMeshAdaptQ(Pk,0.5); a6c.met = a6c.met && a6k.met;   % skew: its own corner (mutation)
[~,~,R6t] = plateMeshAdaptQ(setfield(P3,'cons',[P3.cons pc(30,40)]),0.05); okP = okP + a6c.met + (min(hypot(R6t.X - 30,R6t.Y - 40)) < 1e-9); %#ok<SFLD>
rows(end+1,:) = rec('BS6 point supports and the adapted mesh: plateMeshAdaptQ refuses a point support inside the hole mesh with its message, keeps one inside the four-sided plate a node of every round (parameter lines through it; first refused, roadmap X62), takes one at a corner (always a node; also the corner of a skew plate), and on the free outline keeps the point a node of every round (cases)',4,okP,0,'roadmap X61');
gq = [-sqrt(3/5) 0 sqrt(3/5)]; wq = [5 8 5]/9; [ABD,As] = blIso(1e4,0.3,1); eff = [0 0];
for k = 1:2
    [Xg,Qg] = blGrid(a,a,8*k,8*k); m9 = plateQuad9(plateQuadMesh(Xg,Qg)); R = plateSolveQ(struct('mesh',m9,'ABD',ABD,'As',As,'cons',ss,'press',[q0 0 0 a a],'stab',true));
    [eta9,eG,S] = plateErrorQ(struct('ABD',ABD,'As',As),R); e2 = 0; u2 = 0; Xc = m9.X(m9.quads',:);
    for i = 1:3
        for j = 1:3                               % 3 x 3 Gauss points of each (rectangular) element
            N4 = [(1 - gq(i))*(1 - gq(j)), (1 + gq(i))*(1 - gq(j)), (1 + gq(i))*(1 + gq(j)), (1 - gq(i))*(1 + gq(j))]/4;
            xg = [reshape(Xc(:,1),4,[])'*N4' reshape(Xc(:,2),4,[])'*N4'];
            L3 = @(t) [t*(t - 1)/2, 1 - t^2, t*(t + 1)/2]; Lx = L3(gq(i)); Le = L3(gq(j)); N9 = Lx([1 3 3 1 2 3 2 1 2]).*Le([1 1 3 3 1 2 3 2 2]);
            rG = 0; for n9 = 1:9, rG = rG + N9(n9)*S.rE{n9}; end   % the element field (first written with its centre value: it hid the order of the element)
            Me = [kx(xg(:,1),xg(:,2)) ky(xg(:,1),xg(:,2)) kxy(xg(:,1),xg(:,2))]*Db; Qe = [qx(xg(:,1),xg(:,2)) qy(xg(:,1),xg(:,2))]; dM = rG(:,4:6) - Me; dQ = rG(:,7:8) - Qe;
            e2 = e2 + wq(i)*wq(j)/4*sum(m9.area.*(sum((dM/Db).*dM,2) + sum((dQ/As).*dQ,2))); u2 = u2 + wq(i)*wq(j)/4*sum(m9.area.*(sum((Me/Db).*Me,2) + sum((Qe/As).*Qe,2)));
        end
    end
    eff(k) = eG/sqrt(e2/u2)*isreal(eta9)*all(eta9 >= 0);   % real element errors (mutation of the weights)
end
rows(end+1,:) = rec('BS7a nine-node meshes 8 x 8 and 16 x 16, thin simply supported square: effectivity of the estimate (exact integral of the biquadratic interpolation) in [0.8, 1.2] against the exact Navier moments and shear forces at 3 x 3 Gauss points, the element field interpolated from its nine nodes (largest deviation from 1 / 0.2)',0, ...
    max(abs(eff - 1))/0.2,1,sprintf('effectivity %s',mat2str(round(eff,3))));
[Q4a,a4n] = plateMeshAdaptQ(P6,0.02); [Q9a,a9n] = plateMeshAdaptQ(setfield(P6,'order',9),0.02); %#ok<SFLD>
rows(end+1,:) = rec('BS7b four-sided plate (thin simply supported square) adapted to 2 %: the nine-node mesh meets the target with fewer elements than the four-node mesh (1 if a check fails)',0, ...
    ~(a4n.met && a9n.met && prod(Q9a.map) < prod(Q4a.map)),0,sprintf('4-node %d x %d (%d rounds), 9-node %d x %d (%d rounds)',Q4a.map,numel(a4n.eta),Q9a.map,numel(a9n.eta)));
NM = [1 1 0 0 0 0]'; m8 = plateSkewMesh(sq,linspace(0,1,9),linspace(0,1,9));   % statically determinate hold (first written with the weak springs: they carried 3e-7)
c0 = struct('x1',{0,a},'y1',{0,0},'x2',{0,a},'y2',{0,0},'dof',{true(1,5),logical([0 1 0 0 0])},'row',{1,2});
R = plateSolveQ(struct('mesh',m8,'ABD',ABD,'As',As,'cons',c0,'press',zeros(0,5),'NM',NM,'stab',false)); [eta,~,S] = plateErrorQ(struct('ABD',ABD,'As',As,'NM',NM),R);
R9 = plateSolveQ(struct('mesh',plateQuad9(m8),'ABD',ABD,'As',As,'cons',[c0 blSS(a,a,'Pinned / soft SS (w only)')],'press',zeros(0,5),'NM',NM,'stab',false)); [eta9,~,S9] = plateErrorQ(struct('ABD',ABD,'NM',NM),R9);   % 9-node, no As (mutation)
eta = [eta; eta9]; S.r = [S.r(:,1:6); S9.r; cell2mat(S9.rE')];
rows(end+1,:) = rec('BS8 free thermal expansion (thermal resultants N_T = [1 1 0], held at one corner and in v at the next; four-node with shear, nine-node without): the resultants of plateErrorQ (mechanical part) are zero and so is the estimated error (largest |resultant| / |N_T| + largest element error)',0, ...
    max(abs(S.r(:)))/max(abs(NM)) + max(eta),1e-8,sprintf('resultant %.3g, error %.3g',max(abs(S.r(:))),max(eta)));
ws = struct();
end
