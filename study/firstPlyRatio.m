function [r,A] = firstPlyRatio(M,mat,ang,frac,loads,F,h)
% FIRSTPLYRATIO  first-ply strength ratio of a homogenized laminate under in-plane loads (roadmap X33; Minak DD slide 6, LamSearch DD
%   section 7.2). Plies of material row mat at ang (deg) with thickness fractions frac of the total thickness h (mm), stacked
%   symmetric so that every ply carries the mid-plane strain; loads: 6 x K, one column per load case (rows 1-3 used, N/mm).
%   r: ratio per load case (K x 1) for criterion F.crit 1-5 (resultantRatio); A: in-plane stiffness of the laminate (N/mm).
%   Mechanical loads only (no hygrothermal state).
% Module: study (public)  |  used by: ddSearch, validation
ok = frac > 0; ang = ang(ok); t = frac(ok)*h/2;
L = makeLaminate(M,mat,[ang fliplr(ang)],[t fliplr(t)]);
N = loads(1:3,:)'; r = resultantRatio(M,L,[N zeros(size(N))],F);
if nargout > 1, R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); A = R.A; end
end
