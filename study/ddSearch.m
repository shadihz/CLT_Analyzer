function D = ddSearch(M,mat,plate,loads,H,F,opt)
% DDSEARCH  double-double design (roadmap X33, as LamSearch DD): every [0_k/+-Phi/+-Psi] on a grid Phi <= Psi in 0..90 deg,
%   homogenized (ply strains = mid-plane strains, D = A h^2/12), one block of 4 + k plies of thickness opt.t.
%   D = ddSearch(M,mat,plate,loads,H,F,opt)  material row mat; plate.a x plate.b [mm] simply supported for buckling ([] = none);
%   loads 6 x K load cases (N/mm, N mm/mm; moments only with opt.real, X34); H must be off (no hygrothermal state); F failure settings.
%   opt: step (deg, default 1), zeros k (0), t (0.125), sf (1), buckleCases (default all), mn (Galerkin terms, 6), refine (true),
%   real (0 = homogenized; n = the real stack of n blocks, B included, moments allowed, buckling with D* = D - B A^-1 B; 'auto' =
%   the fewest blocks from the homogenized estimate up whose real stack holds; then the map's n column is the plies of that stack).
%   D.map rows [Phi Psi R lambda n case]: worst first-ply ratio R and buckling factor lambda at one block (Inf / NaN without loads
%   or plate), plies needed n = max(b sf/R, b (sf/lambda)^(1/3)) (b = 4 + k, continuous), control case of R.
%   D.best (ang, R, case), D.thin (ang, n, plies rounded up to blocks), D.pareto (map rows not dominated in R and lambda),
%   D.refined (ang, R: nested local grids of step/10 and step/100 from the grid optimum), D.block, D.zeros.
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): ddOptions (defaults, refusals), ddPoint (one laminate, ddReal / ddRealAt for the real stack), ddRefine; paretoFront.
opt = ddOptions(opt,loads,H); b = 4 + opt.zeros;
v = 0:opt.step:90; [P,Q] = meshgrid(v); keep = P <= Q; P = P(keep); Q = Q(keep); map = zeros(numel(P),6);
for i = 1:numel(P), map(i,:) = ddPoint(M,mat,[P(i) Q(i)],plate,loads,F,opt); end
[~,i] = max(map(:,3)); [~,j] = min(map(:,5));
D = struct('map',map,'best',struct('ang',map(i,1:2),'R',map(i,3),'case',map(i,6)), ...
    'thin',struct('ang',map(j,1:2),'n',map(j,5),'plies',b*ceil(map(j,5)/b - 1e-9)),'pareto',paretoFront(map(:,3),map(:,4)), ...
    'refined',[],'block',b,'zeros',opt.zeros);
D.refined = struct('ang',D.best.ang,'R',D.best.R);
if opt.refine, D.refined = ddRefine(M,mat,D.refined,loads,F,opt); end
end
