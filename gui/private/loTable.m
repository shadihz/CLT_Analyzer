function [d,msg] = loTable(Ol,crit,minPlies)
% LOTABLE  the designs table of a layup optimisation (columns of Results > Layup optimisation: layup bottom to top, objective, buckling and failure factors,
% governs, stiffness index, the five criteria, critical ply of criterion crit, ply t for factor 1) and the status line (proof or
% bound; for the fewest plies whether a thinner laminate is excluded) (old GUI runLayupOpt).
% Module: gui (private)  |  used by: modelLayupOpt
nd = size(Ol.designs,1); k = (1:nd)';
gov = repmat({'failure'},nd,1); gov(Ol.lamB < Ol.lamF) = {'buckling'};
d = [arrayfun(@(j) sprintf('%d',j),k,'UniformOutput',false) arrayfun(@(j) strtrim(sprintf('%g ',[Ol.designs(j,:) fliplr(Ol.designs(j,:))])),k,'UniformOutput',false) ...
    num2cell(Ol.lam) num2cell(Ol.lamB) num2cell(Ol.lamF) gov num2cell(Ol.si) num2cell(Ol.fpfAll) ...
    arrayfun(@(j) sprintf('%d (%s)',Ol.critPly(j,crit),Ol.modes{j,crit}),k,'UniformOutput',false) num2cell(Ol.treq)];
pf = sprintf('NOT proven: search limit reached, the optimum is at most %.4g',Ol.bound); if Ol.proven, pf = sprintf('proven optimum (%d search nodes)',Ol.nodes); end
extra = ''; if minPlies && Ol.provenBelow, extra = '; no thinner laminate can carry the loads'; end
msg = sprintf('Layup optimisation: %d plies, %s%s. Buckling: simply supported, closed form (with shear: Galerkin series), D16/D26 neglected; check the design with the plate solver.',Ol.plies,pf,extra);
end
