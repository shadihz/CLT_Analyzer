function eHTp = freeStrain(R,NM)
% Module: plate (private)  |  used by: recoverPlies
% hygrothermal free strain per ply surface (a temperature gradient varies within a ply); zero when the hygrothermal load is not
% applied to the plate, or the stresses would not sum to N, M
eHTp = repelem(R.eHTply,1,2); if isfield(R,'eHTsurf'), eHTp = R.eHTsurf; end
if ~any(NM(:)), eHTp = 0*eHTp; end
end
