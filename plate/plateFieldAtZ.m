function v = plateFieldAtZ(Rec,R,code,z,k)
% PLATEFIELDATZ  element value of a ply field at depth z (roadmap C2).
%   v = plateFieldAtZ(Rec,R,code,z)  Rec = plateRecover result, R = cltAnalyze result, z depth from the mid-plane [mm].
%   code as the field list of the GUI: 12..17 ply stresses (sigma_1, sigma_2, tau_12, sigma_x, sigma_y, tau_xy), linear between the bottom
%   and top value of the ply that holds z (stress is linear through a ply); 18 failure index of that ply. At an interface the ply above counts.
%   k optional: the ply to use, so that a value at an interface can be taken from the ply below (z must lie in ply k).
% Module: plate (public)  |  used by: <GUI>, validation
zi = R.z(:); n = numel(zi) - 1; tol = 1e-9*(zi(end) - zi(1));
if z < zi(1) - tol || z > zi(end) + tol, error('plateFieldAtZ:z','Depth %g mm is outside the laminate (%g to %g mm).',z,zi(1),zi(end)); end
if nargin < 5
    k = min(find(z >= zi(1:n) - tol,1,'last'),n); if isempty(k), k = 1; end
elseif z < zi(k) - tol || z > zi(k + 1) + tol
    error('plateFieldAtZ:z','Depth %g mm is not in ply %d (%g to %g mm).',z,k,zi(k),zi(k + 1));
end
switch code
    case {12,13,14,15,16,17}
        a = {Rec.sg1,Rec.sg2,Rec.st12,Rec.sgx,Rec.sgy,Rec.stxy}; a = a{code - 11};
        t = min(max((z - zi(k))/(zi(k + 1) - zi(k)),0),1); v = (1 - t)*a(:,2*k - 1) + t*a(:,2*k);
    case 18
        v = Rec.FIply(:,k);
    otherwise
        error('plateFieldAtZ:code','Field %d does not vary through the thickness here: only ply stresses (12 to 17) and the ply failure index (18).',code);
end
end
