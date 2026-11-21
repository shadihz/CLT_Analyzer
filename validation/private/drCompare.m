function [eU,eR] = drCompare(SG,SQ,UQ)
% group DR (roadmap X44): a plateSolve result SG against the plateSolveQ result SQ on the grid's own nodes, matched by coordinates:
% max relative nodal difference eU (UQ(S) = nodal DOF table) and max secant-ratio difference eR (elements matched by their centres)
[~,ix] = ismembertol([SQ.X SQ.Y],[SG.X(:) SG.Y(:)],1e-9,'ByRows',true); UG = UQ(SG); UG = UG(ix,:);
eU = max(abs(UQ(SQ) - UG),[],'all')/max(abs(UG),[],'all');
[~,ie] = ismembertol([SQ.mesh.xc SQ.mesh.yc],[SG.mesh.xcE(:) SG.mesh.ycE(:)],1e-9,'ByRows',true);
eR = 0; if isfield(SQ,'secant'), eR = max(abs(SQ.secant.ratio - SG.secant.ratio(ie,:)),[],'all'); end   % X79: also results without nonlinear shear
end
