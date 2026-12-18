function [rows,ws] = v_EI(rows)
% EI. laminate zones on the rectangular plate (roadmap X33 stage B, ply drops; plan docs/plans/X33.md): P.zones (rect, ABD, As)
%   in plateSolve (static, buckling), plateZoneFailure. References: one laminate (identity), the stepped beam in cylindrical bending
%   (virtual work, closed form), Xiang and Wang 2002 (J. Sound Vib. 250(3), 503-517) Table 2, exact buckling of stepped SS plates.
ws = struct(); M = libraryMaterial('T300/5208 carbon/epoxy');
rows = ei1(rows,M); rows = ei3(rows,M); rows = ei4(rows); rows = ei5(rows,M); rows = ei6(rows,M); rows = ei7(rows,M);
end

function rows = ei7(rows,M)
% EI7 an element whose centroid lies on a zone edge belongs to the zone (inclusive): 200 x 100 plate, 20 x 10 elements (centroids at
% x = 5, 15, ..., y = 5, 15, ...), zone [15 15 45 35] holds the centroids x = 15, 25, 35, 45 and y = 15, 25, 35: 12 elements
[R,L] = eiLam(M,[0 90 90 0],0.125); P = ssPlateInput(R,L,200,100,20,10); P.press = [1e-3 0 0 200 100];
P.zones = struct('rect',[15 15 45 35],'ABD',R.ABD,'As',P.As); n = nnz(plateSolve(P).zone.id == 1);
rows(end+1,:) = rec('EI7 laminate zones: an element whose centroid lies on the zone edge belongs to the zone (12 elements of a 20 x 10 grid)',12,n,0,'roadmap X33 stage B (mutation lever)');
end

function rows = ei1(rows,M)
% EI1 one zone over the whole plate with the plate's laminate = no zones; EI2 two zones of the same laminate = no zones
[R,L] = eiLam(M,[0 90 45 -45 -45 45 90 0],0.125); P = ssPlateInput(R,L,200,120,20,12); P.press = [1e-3 0 0 200 120];
P.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0]; z = @(r) struct('rect',r,'ABD',P.ABD,'As',P.As);
Pb = P; Pb.analysis = 'buckle'; Pb.nmodes = 1; w0 = plateSolve(P).w; l0 = plateSolve(Pb).buck.lambda(1);
e = @(Z) max(abs(eiW(P,Z) - w0(:)))/max(abs(w0(:))) + abs(eiL(Pb,Z)/l0 - 1);
rows(end+1,:) = rec('EI1 laminate zones: one zone over the whole plate with the plate''s laminate = the plate without zones (deflection and buckling, relative)',0, ...
    e(z([0 0 200 120])),1e-12,'roadmap X33 stage B');
rows(end+1,:) = rec('EI2 laminate zones: two zones (halves) of the plate''s laminate = the plate without zones (deflection and buckling, relative)',0, ...
    e([z([0 0 100 120]) z([100 0 200 120])]),1e-12,'roadmap X33 stage B');
end

function rows = ei3(rows,M)
% EI3 stepped strip in cylindrical bending (y edges symmetry planes): SS at x = 0, a; [0/90]s for x < 120, [0/90]2s beyond;
% classical (transverse shear x 100); centre deflection = int M m / D11 dx (virtual work)
a = 300; q = 1e-3; [R1,L1] = eiLam(M,[0 90 90 0],0.125); [R2,L2] = eiLam(M,[0 90 0 90 90 0 90 0],0.125);
P = ssPlateInput(R1,L1,a,20,60,2); P.As = 100*P.As; for k = 3:4, P.cons(k).dof = typeFlags('Symmetry plane','h'); end
P.press = [q 0 0 a 20]; P.zones = struct('rect',[120 0 a 20],'ABD',R2.ABD,'As',100*shearStiffness(R2,L2,5/6));
Res = plateSolve(P); wc = interp1(Res.mesh.xs,Res.w(:,2),a/2);
D = @(x) R1.D(1,1)*(x < 120) + R2.D(1,1)*(x >= 120); Mx = @(x) q*x.*(a - x)/2; m = @(x) min(x,a - x)/2;
w = integral(@(x) Mx(x).*m(x)./D(x),0,a,'Waypoints',120);
rows(end+1,:) = rec('EI3 laminate zones: stepped strip in cylindrical bending ([0/90]s | [0/90]2s at x = 120 of 300 mm, SS, pressure): centre deflection against the stepped beam (virtual work, D11 per zone)',w, ...
    wc,0.005,sprintf('closed form %.5g mm, FE %.5g mm',w,wc));
end

function rows = ei4(rows)
% EI4 Xiang and Wang 2002 Table 2, one-step SS plates, uniaxial load in x ((beta, gamma) = (1, 0)), nu = 0.3, isotropic:
% lambda = N L^2/(pi^2 D1); plate aL x L, thickness h1 for x < b aL, h2 beyond (b is a fraction of the length: the a = 2 values
% fit only so, and Table 1 then saturates at the thin half-square; Figure 2 labels it bL); classical (transverse shear x 100)
T = [5.7436 4.9654 4.5131; 7.6886 6.0456 5.1516; 10.430 7.7696 5.8978; 5.0009 4.5310 4.3008; 5.8262 4.7003 4.3989; 6.8621 4.7862 4.4553];
ar = [1 1 1 2 2 2]; hr = [1.2 1.5 2.0 1.2 1.5 2.0]; bb = [0.3 0.5 0.7]; Mi = isotropicMaterial('xw',70,0.3,2700); Lw = 100; e = zeros(6,3);
[R1,L1] = eiLam(Mi,0,1); D1 = R1.D(1,1);
for i = 1:6
    for j = 1:3
        [R2,L2] = eiLam(Mi,0,hr(i)); P = ssPlateInput(R1,L1,ar(i)*Lw,Lw,40*ar(i),40); P.As = 100*P.As;
        P.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0]; P.analysis = 'buckle'; P.nmodes = 1;
        P.zones = struct('rect',[bb(j)*ar(i)*Lw 0 ar(i)*Lw Lw],'ABD',R2.ABD,'As',100*shearStiffness(R2,L2,5/6));
        e(i,j) = plateSolve(P).buck.lambda(1)*Lw^2/(pi^2*D1)/T(i,j) - 1;
    end
end
rows(end+1,:) = rec('EI4 laminate zones: buckling of one-step simply supported plates, uniaxial load across the step (a = 1, 2; h2/h1 = 1.2, 1.5, 2.0; step at 0.3, 0.5, 0.7): against Xiang and Wang 2002 Table 2 (18 values, max |relative error|)',0, ...
    max(abs(e(:))),0.01,sprintf('J. Sound Vib. 250(3) Table 2; errors %s %%',mat2str(round(1000*e')/10)));
end

function rows = ei5(rows,M)
% EI5 first-ply factor per zone (plateZoneFailure): a plate covered by one zone under uniform Nx = the laminate's ratio (resultantRatio)
[R0,L0] = eiLam(M,[0 90 90 0],0.125); [R1,L1] = eiLam(M,[20 -20 66 -66 -66 66 -20 20],0.125);              % symmetric: a pure Nx state
P = ssPlateInput(R0,L0,200,100,10,5); P.lines = [1 0 0 100 0 0; 2 0 0 -100 0 0]; F = defaultFail(4);
P.zones = struct('rect',[0 0 200 100],'ABD',R1.ABD,'As',shearStiffness(R1,L1,5/6));
ff = plateZoneFailure(plateSolve(P),M,{L0,L1},F); r = resultantRatio(M,L1,[-100 0 0 0 0 0],F);
rows(end+1,:) = rec('EI5 plateZoneFailure: plate covered by a zone [+-20/+-66]s under Nx = -100 N/mm: every element''s first-ply factor = the zone laminate''s (max relative difference)',0, ...
    max(abs(ff/r - 1)),1e-6,sprintf('roadmap X33 stage B; ratio %.4f (the plate''s own [0/90]s: %.4f)',r,resultantRatio(M,L0,[-100 0 0 0 0 0],F)));
end

function rows = ei6(rows,M)
% EI6 refusals: zones with natural frequencies, transient, hygrothermal resultants, RZT
[R,L] = eiLam(M,[0 90 90 0],0.125); P = ssPlateInput(R,L,100,100,4,4); P.press = [1e-3 0 0 100 100];
P.zones = struct('rect',[0 0 50 100],'ABD',R.ABD,'As',P.As);
bad = {setfield(P,'NM',[1;0;0;0;0;0]),setfield(P,'theory','rzt')}; ok = 0; %#ok<SFLD>
for k = 1:2
    try, plateSolve(bad{k}); catch e, ok = ok + strcmp(e.identifier,'plateSolve:zones'); end
end
P.I = [1.6e-9 0 1.6e-9/12]; P.trans = struct('hist','step','td',0,'T',0,'dt',0,'zeta',0);   % X105: zones carry mass, so these two run
for an = {'modal','transient'}, try, plateSolve(setfield(P,'analysis',an{1})); ok = ok + 1; catch, end, end %#ok<SFLD>
rows(end+1,:) = rec('EI6 laminate zones refused with hygrothermal resultants and RZT (plateSolve:zones); natural frequencies and transient run since X105 (count of the four outcomes)',4,ok,0,'roadmap X33 stage B scope, X105');
end

function [R,L] = eiLam(M,ang,t)
L = makeLaminate(M,1,ang,t); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
end

function w = eiW(P,Z)
P.zones = Z; w = plateSolve(P).w; w = w(:);
end

function l = eiL(P,Z)
P.zones = Z; l = plateSolve(P).buck.lambda(1);
end
