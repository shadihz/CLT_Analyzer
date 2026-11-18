function [rows,ws] = v_DK(rows)
% DK. large-deflection first-ply failure of centrally loaded plates (roadmap X28b, docs/plans/X28b.md): Kam, Sher, Chao, Chang 1996
%   (Int. J. Solids Struct. 33, 375-398) Tables 4 and 6-9, experiments of Kam and Sher 1995. Sources: benchmarks/kam1996.source.txt.
%   Tolerances fixed in the plan before the first run.
z6 = zeros(6,1); m = matNames(); H = defaultEnv(); H.on = false;
% DK1 Table 4: normalised centre deflection w/h under uniform load, 16-ply laminates I-IV (Table 3 material), simply supported with
% immovable edges and clamped; a/h not stated (Reddy and Reddy 1992 not supplied): 100 assumed
Mr = libraryMaterial({m.T300}); vr = {'E1',132.5;'E2',10.8;'G12',5.7;'G13',5.7;'G23',3.4;'nu12',0.24}; for k = 1:size(vr,1), Mr.(vr{k,1}) = vr{k,2}; end
lay = {[45 -45 90 0 45 90 -45 0],[45 -45 0 90 45 0 -45 90],[45 0 -45 0 -45 90 0 45],[45 0 -45 0 -45 0 45 0]};
pn = [9689.1 9030.1 6177.7 4517.8; 5144.9 3833.8 2442.6 2083.1]; wk = [1.950 1.913 1.842 1.838; 1.282 1.163 1.055 1.066];
h = 16*0.127; a = 100*h; wg = zeros(2,4); tp = {'Simply supported (hard)','Fixed (all DOF)'};
for bc = 1:2, for k = 1:4
    L = makeLaminate(Mr,1,[lay{k} fliplr(lay{k})],0.127); R = cltAnalyze(Mr,L,z6,0,H); P = ssPlateInput(R,L,a,a,16,16,tp{bc});
    if bc == 1, Pf = ssPlateInput(R,L,a,a,16,16,'In-plane fixed (u,v)'); P.cons = [P.cons Pf.cons]; end    % immovable edges
    P.press = [pn(bc,k)*10.8e3/100^4 0 0 a a]; P.nlin = struct('on',true,'steps',20,'tol',1e-6,'maxit',30);
    Rs = plateSolve(P); wg(bc,k) = max(abs(Rs.w(:)))/h;
end, end
rows(end+1,:) = rec('DK1 Kam et al. 1996 Table 4: large-deflection centre deflection w/h of 16-ply laminates I-IV under uniform load, simply supported (immovable) and clamped, 16 x 16 mesh, a/h = 100 assumed (largest relative difference)', ...
    0,max(abs(wg(:)./wk(:) - 1)),0.02,sprintf('ours %s; Kam %s',mat2str(round(wg,3)),mat2str(wk)));
% DK2-DK4 Tables 6-9: Q-1115 cross-ply plates, a = 100 mm, partially clamped (rotations held, in-plane free), centre point load,
% Kam's idealisation (point force, node spacing of their 3 x 3 nine-node quarter mesh: 12 x 12 four-node); criteria i, ii, vi, vii
Mk = libraryMaterial({m.T300}); vk = {'E1',142.5;'E2',9.79;'G12',4.72;'G13',4.72;'G23',1.192;'nu12',0.27;'Xt',2193.5;'Xc',2457.0;'Yt',41.3;'Yc',206.8;'S',78.78};
for k = 1:size(vk,1), Mk.(vk{k,1}) = vk{k,2}; end
lk = {[0 0 90 90],[0 90 0 90],[0 0 90],[0 90]}; ah = [80.645 80.645 105.26 152.67]; meas = [253.60 317.74 157.34 158.08];
kL = [229.11 267.55 224.19 238.60; 290.12 355.47 280.81 304.13; 108.26 122.86 107.06 112.77; 64.94 76.04 64.03 68.30];
kN = [267.08 330.91 257.35 280.44; 337.26 443.07 320.64 356.23; 147.61 185.31 144.42 157.78; 150.00 220.35 144.06 166.40];
cr = [1 2 3 4]; gl = zeros(4,4); gn = gl; nl = struct('on',true,'steps',25,'tol',1e-6,'maxit',30); s = sqrt(pi)*5; fp = zeros(4,2,3); f6 = zeros(1,3);
for k = 1:4
    th = [lk{k} fliplr(lk{k})]; L = makeLaminate(Mk,1,th,100/ah(k)/numel(th)); R = cltAnalyze(Mk,L,z6,0,H); Q = 2.5*meas(k);
    P = ssPlateInput(R,L,100,100,12,12,'Clamped'); P.pts = [50 50 0 0 Q 0 0]; Rl = plateSolve(P); Pn = P; Pn.nlin = nl; Rn = plateSolve(Pn);
    for c = 1:4, F = defaultFail(cr(c)); gl(k,c) = Q*djFl(Rl,R,L,F); gn(k,c) = Q*djFl(Rn,R,L,F); end
    for q = 1:3                                                          % contact patch (square of the applicator's area) on 12, 24, 48 elements
        Pp = ssPlateInput(R,L,100,100,12*2^(q-1),12*2^(q-1),'Clamped'); Pp.press = [Q/s^2 50-s/2 50-s/2 50+s/2 50+s/2]; Pp.nlin = nl; Rp = plateSolve(Pp);
        fp(k,1,q) = Q*djFl(Rp,R,L,defaultFail(1)); fp(k,2,q) = Q*djFl(Rp,R,L,defaultFail(3));
        if k == 1, Pq = P; Pq.nx = 12*2^(q-1); Pq.ny = Pq.nx; Pq.nlin = nl; Rq = plateSolve(Pq); f6(q) = Q*djFl(Rq,R,L,defaultFail(1)); end
    end
end
rows(end+1,:) = rec('DK2 Kam et al. 1996 Tables 6-9: linear first-ply failure loads of the four Q-1115 cross-ply plates (maximum stress, maximum strain, Tsai-Hill, Tsai-Wu), point load on Kam''s node spacing, within 5 % (largest relative difference)', ...
    0,max(abs(gl(:)./kL(:) - 1)),0.05,sprintf('ours %s N',mat2str(round(gl,1))));
rows(end+1,:) = rec('DK3 the same, nonlinear (large deflection) first-ply failure loads within 5 % (largest relative difference)',0,max(abs(gn(:)./kN(:) - 1)),0.05,sprintf('ours %s N',mat2str(round(gn,1))));
rows(end+1,:) = rec('DK4 the large-deflection effect: nonlinear / linear first-ply failure load within 3 % of Kam''s ratio (largest relative difference)',0,max(abs((gn(:)./gl(:))./(kN(:)./kL(:)) - 1)),0.03, ...
    sprintf('ratios ours %s, Kam %s',mat2str(round(gn(:,1)'./gl(:,1)',3)),mat2str(round(kN(:,1)'./kL(:,1)',3))));
fx = zeros(4,2); er = fx; for k = 1:4, for c = 1:2, e = richardsonEstimate(squeeze(fp(k,c,:))',2); fx(k,c) = e.fext; er(k,c) = e.err; end, end
rows(end+1,:) = rec('DK5 Kam and Sher experiments (acoustic emission, mean of 4 specimens): our nonlinear maximum stress and Tsai-Hill first-ply failure loads with the load on the applicator''s contact area (Richardson on 12 / 24 / 48 elements) within 15 % (largest relative difference)', ...
    0,max(abs(fx(:)./[meas meas]' - 1)),0.15,sprintf('ours %s N; measured %s N',mat2str(round(fx',1)),mat2str(meas)));
rows(end+1,:) = rec('DK6 mesh study: the point-load first-ply failure load falls with refinement (no converged value, [0_2/90_2]s, maximum stress), the contact-patch values converge (estimated error <= 3 %) (count of violations)', ...
    0,double(~(f6(1) > f6(2) && f6(2) > f6(3))) + nnz(~(er(:) <= 0.03)),0,sprintf('point load 12 / 24 / 48: %s N; patch error estimates %s',mat2str(round(f6,1)),mat2str(round(er(:)',3))));
ws = struct();
end
