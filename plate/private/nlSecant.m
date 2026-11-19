function sec = nlSecant(P,nl)
% Module: plate (private)  |  used by: plateStaticResult
% Res.secant of a large-deflection result with nonlinear in-plane shear (roadmap X43): the ply secant ratios of every stored Newton
% step from its centroid strains (von Karman term included), in the form of plateSecant (ratio, e6, iter, converged, warn, hist)
T = secantTerms(P.sec.R,P.sec.L); rp = P.sec.ro(P.sec.L.mat(:),:);
rh = cellfun(@(e) plySecant(T,rp,e),nl.e6hist,'UniformOutput',false);
sec = struct('ratio',rh{end},'e6',nl.e6hist{end},'iter',nl.iter(2:end),'converged',nl.converged,'warn',{{}}, ...
    'hist',struct('lambda',nl.lambda(2:end),'e6hist',{nl.e6hist},'ratio',{rh}));
end
