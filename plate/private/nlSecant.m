function sec = nlSecant(P,nl)
% Module: plate (private)  |  used by: plateStaticResult, plateSolveQ
% Res.secant of a large-deflection result with nonlinear in-plane shear (roadmap X43): the ply secant ratios of every stored Newton
% step from its centroid strains (von Karman term included), in the form of plateSecant (ratio, e6, iter, converged, warn, hist); [] without P.sec
sec = []; if ~isfield(P,'sec') || isempty(P.sec), return; end
c = secantLaw(P.sec);
rh = cellfun(@(e) plySecant(c.T,c.rp,e),nl.e6hist,'UniformOutput',false);
sec = struct('ratio',rh{end},'e6',nl.e6hist{end},'iter',nl.iter(2:end),'converged',nl.converged,'warn',{{}}, ...
    'hist',struct('lambda',nl.lambda(2:end),'e6hist',{nl.e6hist},'ratio',{rh}));
end
