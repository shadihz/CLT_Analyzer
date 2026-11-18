function [rows,ws] = v_BX(rows)
% BX. leftovers of X62 and X64 (roadmap X65): strongly skewed rhombic plates (Huang, McGee, Leissa, Kim 1995 Table 5), the rigid-mode
% filter of the free vibration, corner grading, Chia 1980 (BX6), radial grading (BX5). Tolerances fixed before the first run
% (docs/plans/X65.md). BX4 left out: the hard-support energy rate on uniform 30 deg meshes 8-128 is 0.762 0.686 0.617, still far from
% Burton-Sinclair lambda = 0.5 at its 120 deg corners (0.2 quoted until X66; pre-asymptotic, falling toward 0.5; grading at a fixed ratio shrinks the singular part and hides it further).
PS = blRhomb(75,24);
R = plateSolveSkew(PS);
rows(end+1,:) = rec('BX8 rigid-mode filter: a simply supported 75 deg rhombic plate with u, v free everywhere (uniform 24 x 24 nine-node, thin): the three in-plane rigid-body modes are counted and the lowest returned mode is a bending mode (first: an in-plane rigid mode at 0.03 Hz passed the absolute 0.01 Hz threshold) (1 if a check fails)',0, ...
    ~(R.modal.nrigid == 3 && strcmp(R.modal.type{1},'bending')),0,sprintf('nrigid %d, mode 1 %s at %.4g Hz',R.modal.nrigid,R.modal.type{1},R.modal.f(1)));
% Huang 1995 Table 5, omega c^2 sqrt(rho h / D), bending modes only (an elastic in-plane mode can lie among them on these meshes)
D = 1e4*0.1^3/(12*(1 - 0.3^2)); Om = @(R) 2*pi*R.modal.f(strcmp(R.modal.type,'bending'))'*100^2*sqrt(2e-10/D); nX = [32 48]; RX = [256 1024];   % lines and ratio chosen by a mesh study before the rows (ratio 16 at 24 lines: 2.2 % and 7.6 %)
ref = {[62.409 104.95 147.67 196.29 205.86],[199.28 283.06 358.45 438.83 524.41]}; tol = [0.01 0.02]; e = zeros(2,2); gO = cell(1,2);
for k = 1:2
    PS = blRhomb(45 + 15*k,nX(k)); PS.nmodes = 8; o = Om(plateSolveSkew(PS)); e(k,2) = max(abs(o(1:5)./ref{k} - 1));
    PS.quadOn = true; [PG,whyG] = plateScenarioQ(PS,RX(k)); o = Om(plateSolveSkew(PG)); e(k,1) = max(abs(o(1:5)./ref{k} - 1));
    gO{k} = sprintf('%s (uniform %d x %d: %.1f %%; %s)',mat2str(round(o(1:5),2)),nX(k),nX(k),100*e(k,2),strjoin(whyG,', '));
end
rows(end+1,:) = rec(sprintf('BX1 Huang et al. 1995 Table 5, simply supported 60 deg rhombic plate: Auto scenario on the four-sided plate (32 x 32 nine-node, ratio 256: lines graded to the obtuse corners) gives the five lowest bending frequency parameters within 1 %% (largest relative error)'),0, ...
    e(1,1),tol(1),sprintf('ours %s, Huang %s',gO{1},mat2str(ref{1})));
rows(end+1,:) = rec(sprintf('BX2 the same at 75 deg (obtuse corners 165 deg, corner exponent 0.09; 48 x 48, ratio 1024): within 2 %% (largest relative error)'),0, ...
    e(2,1),tol(2),sprintf('ours %s, Huang %s',gO{2},mat2str(ref{2})));
P3 = blRhomb(60,24); P3.quadOn = true; C = P3.corners;
xy =(1-0.3)*(1-0.7)*C(1,:) + 0.3*(1-0.7)*C(2,:) + 0.3*0.7*C(3,:) + (1-0.3)*0.7*C(4,:); P3.pts = [xy 0 0 -1 0 0];
[Q3,why3] = plateScenarioQ(P3,16); [~,i3] = min(diff(Q3.st{1}(3:end-2))); s3 = mean(Q3.st{1}(i3 + 2:i3 + 3));
rows(end+1,:) = rec('BX3 Auto scenario on a 60 deg four-sided plate with a point load at the image of (s, t) = (0.3, 0.7): the densest inner s-lines lie at s = 0.3 (inverse corner map; the bounding-box shortcut put them at x / a = 0.49) (distance in s)',0, ...
    abs(s3 - 0.3),0.02,sprintf('densest inner s-lines at %.3f; %s',s3,strjoin(why3,', ')));
% large-amplitude free vibration (stage D with Chia 1980, Nonlinear Analysis of Plates, eqs. 4-124 to 4-129, p. 184; supplied): simply
% supported square, normal in-plane displacement held, tangential free; one-term solution Z = cn(mu t, kappa), T / T0 from eq. 4-129
a = 100; [ABD1,As1] = blIso(1e4,0.3,1); nu = 0.3; fx = logical([1 0 1 0 1]); fy = logical([0 1 1 1 0]); z = zeros(0,6);
cC = struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fx,fx,fy,fy},'row',{1,2,3,4});
PC = struct('a',a,'b',a,'ABD',ABD1,'As',As1,'cons',cC,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',false, ...
    'analysis','modal','nmodes',1,'I',2e-9*[1 0 1/12],'corners',[0 0; a 0; a a; 0 a],'map',[8 8],'order',9);
RM = plateSolveSkew(PC); T0 = 1/RM.modal.f(1); U1 = RM.modal.U(:,1); U1 = U1/max(abs(U1(3:5:end)));
B = 3*((3 - nu^2)*2 + 4*nu); eT = zeros(1,2); gT = cell(1,2); Wm = [0.5 1];
for k = 1:2
    kap2 = 1/(2 + 32/(Wm(k)^2*B)); ch = 2/pi*2*ellipke(kap2)/sqrt(4 + Wm(k)^2*B/4);    % eq. 4-129 with lambda = 1 (MATLAB ellipke takes m = kappa^2)
    Tn = blPeriod(PC,Wm(k)*U1,T0,[a a]/2); eT(k) = abs(Tn/ch - 1); gT{k} = sprintf('W = %g: %.4f against %.4f',Wm(k),Tn,ch);
end
rows(end+1,:) = rec('BX6 Chia 1980 eq. 4-129: large-amplitude free vibration of an immovably simply supported square (four-sided plate 8 x 8 nine-node, a/h = 100, start from the first mode shape, undamped): the period ratio T / T0 at amplitudes w / h = 0.5 and 1 within 2 % of the one-term solution (largest relative difference)',0, ...
    max(eT),0.02,strjoin(gT,'; '));
% radial grading around points on the free outline (stage C): the BV4 case
sq = [0 0; a 0; a a; 0 a]; P5 = struct('a',a,'b',a,'ABD',ABD1,'As',As1,'cons',blSS(a,a,'Simply supported (hard)'),'press',[1e-3 0 0 a a],'pts',[30 40 0 0 -1 0 0], ...
    'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',true,'outline',sq,'tri',[a/10 1],'cut',z,'triOn',true);
[Q5,why5] = plateScenarioQ(P5,4); m5 = plateTriOutlineMesh(sq,z,Q5.tri,[30 40],Q5.triField); m0 = plateTriOutlineMesh(sq,z,P5.tri,[30 40]);
h5 = sqrt(4*m5.area/sqrt(3)); near = hypot(m5.xc - 30,m5.yc - 40) < 10;
rows(end+1,:) = rec('BX5 Auto scenario on the free outline with a point load at (30, 40) (h = a/10, ratio 4, the BV4 case): radial grading keeps the median element size within 10 mm of the load at most h/2 and the element count at most 1.5 times the uniform mesh (BV4: 4.6 times with the line grading) (1 if a check fails)',0, ...
    ~(median(h5(near)) <= 0.5*a/10 && m5.E <= 1.5*m0.E),0,sprintf('median size near the load %.2f mm, %d elements against %d uniform (%.2f times); %s',median(h5(near)),m5.E,m0.E,m5.E/m0.E,strjoin(why5,', ')));
ws = struct();
end
