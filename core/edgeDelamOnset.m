function O = edgeDelamOnset(M,L,ifc,Gc)
% EDGEDELAMONSET  onset of edge delamination of a laminate strip in tension by the strain energy release rate (roadmap X15).
%   O = edgeDelamOnset(M,L,ifc,Gc)   O'Brien 1982 (ASTM STP 775): G = eps^2 t (ELAM - E*) / 2 (Eq. 10), independent of the
%   delamination size; onset at eps_c = sqrt(2 Gc / (t (ELAM - E*))) (Eq. 11). ifc = the interfaces taken as fully delaminated
%   (k = between ply k and k + 1, ply 1 = bottom), Gc critical strain energy release rate [N/mm = kJ/m^2]; stiffness without environment.
%   ELAM = 1 / (inv(A)_11 t) (Eq. 1); E* = sum(E_i t_i) / t over the sublaminates (Eq. 2), each E_i also from Eq. 1, so the
%   bending-extension coupling of the sublaminates is neglected, as O'Brien found necessary (his appendix B).
%   O.Elam, O.Estar [MPa], O.t [mm], O.GperEps2 = G / eps^2 [N/mm], O.epsC onset strain (Inf when no energy is released), O.sigC =
%   ELAM epsC [MPa]. Not included: curing stresses, the mode mix (one Gc for every interface), growth after onset. An estimate.
% Module: core (public)  |  used by: validation
n = numel(L.t);
if isempty(ifc) || any(ifc < 1 | ifc > n - 1 | ifc ~= round(ifc))
    error('edgeDelamOnset:interface','Interfaces must be whole numbers from 1 to %d (between ply k and ply k + 1).',n - 1);
end
sub = @(k) structfun(@(f) f(k),L,'UniformOutput',false);
Ex = @(k) 1/([1 0 0]*(getfield(cltAnalyze(M,sub(k),zeros(6,1),0,defaultEnv()),'A')\[1; 0; 0]))/sum(L.t(k)); %#ok<GFLD>
cut = [0 unique(ifc(:))' n]; O.t = sum(L.t); O.Elam = Ex(1:n); O.Estar = 0;
for i = 1:numel(cut) - 1, k = cut(i) + 1:cut(i + 1); O.Estar = O.Estar + Ex(k)*sum(L.t(k))/O.t; end
O.GperEps2 = O.t*(O.Elam - O.Estar)/2;
O.epsC = sqrt(Gc/max(O.GperEps2,0)); O.sigC = O.Elam*O.epsC;
end
