function pmcCheckModel(o,P,M)
% Module: study (private)  |  used by: pmcCheck
% buckling needs an in-plane load (edge line load or in-plane patch), natural frequencies the density of every material
inPlane = (isfield(P,'lines') && any(P.lines(:,4:5),'all')) || (isfield(P,'ipatch') && any(P.ipatch(:,1:2),'all'));
if ismember('buckle',o.out) && ~inPlane, error('plateMonteCarlo:buckle','Buckling needs an in-plane load (edge line load or in-plane patch).'); end
if ismember('freq',o.out) && any(M.rho <= 0), error('plateMonteCarlo:mass','Natural frequencies need the density of every material.'); end
end
