function O = freeEdgeDelam(M,L,F,Ft)
% FREEEDGEDELAM  edge delamination onset of a laminate strip with the interface chosen from the free-edge stresses (roadmap X55).
%   O = freeEdgeDelam(M,L,F,Ft)   F = freeEdge result under the applied Nx, Ft = the same with Nx = 0 (environment only; [] when
%   the environment is off). The interface k is the one with the largest averaged mechanical sz (F.szAvg - Ft.szAvg) among the
%   interfaces between unlike plies (other angle or material; a split between like plies releases no energy), plus its mirror
%   n - k for a symmetric laminate; Gc = the smaller GIc of the two plies' materials [N/mm]; onset by O'Brien's energy criterion
%   (edgeDelamOnset). Checked: picks O'Brien's own interfaces (rows AW21, AW22).
%   O.ifc chosen interfaces, O.Gc, O.epsC onset strain, O.sigC [MPa], O.factor = epsC / mechanical ex (onset load / applied Nx),
%   O.why = reason when there is no onset (epsC NaN; also for Nx <= 0: O'Brien's model is for tension). Not included: curing-stress energy in G, mode-dependent Gc (ROADMAP X55).
% Module: core (public)  |  used by: gui, validation
n = numel(L.t); sz = F.szAvg(:)'; ex = F.ex;
if ~isempty(Ft), sz = sz - Ft.szAvg(:)'; ex = ex - Ft.ex; end
O = struct('ifc',[],'Gc',NaN,'epsC',NaN,'sigC',NaN,'factor',NaN,'why','');
if ~(ex > 0), O.why = 'no tensile axial strain (Nx <= 0): O''Brien''s onset model is for tension'; return; end
like = L.th(1:n-1) == L.th(2:n) & L.mat(1:n-1) == L.mat(2:n);
sz(like) = -Inf; [smax,k] = max(sz);
if isempty(k) || ~(smax > 0)
    O.why = 'no tensile sz at an interface between unlike plies: no edge delamination onset'; return
end
O.ifc = k;
if isequal(L.th,flipud(L.th)) && isequal(L.mat,flipud(L.mat)) && isequal(L.t,flipud(L.t)), O.ifc = unique([k n-k]); end
O.Gc = min(M.GIc(L.mat([k k+1])));
if ~(O.Gc > 0), O.why = 'GIc of the plies at the interface not given: no onset estimate'; return; end
D = edgeDelamOnset(M,L,O.ifc,O.Gc); O.epsC = D.epsC; O.sigC = D.sigC; O.factor = D.epsC/ex;
end
