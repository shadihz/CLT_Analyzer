function [P,why] = plateScenarioQ(P,ratio)
% PLATESCENARIOQ  scenario rules of plateMeshAdvice on the general meshes (roadmap X62).
%   [P,why] = plateScenarioQ(P,ratio)   P = GUI plate input on the free outline (P.triOn) or the four-sided plate (P.quadOn);
%   ratio = largest / smallest element (default 4). The attractors of plateMeshAdvice (holes, cutouts, notch roots, point loads and
%   supports, fixed or clamped edges) become a size field P.triField for the free outline (size hmax / ratio at the attractors,
%   growing linearly to hmax = P.tri(1) a quarter plate length away, as the grid grading) or graded parameter lines P.st for the
%   four-sided plate (attractors in (s, t) of quadAttract: obtuse corners, points through the inverse corner map, fixed or clamped
%   sides; X65). why = the features graded toward (report text); nothing to grade toward: P unchanged.
% Module: plate (public)  |  used by: <GUI>, validation
if nargin < 2, ratio = 4; end
if ~(isfield(P,'triOn') && P.triOn)
    [as,at,why] = quadAttract(P);
    if ~isempty(why), P.st = {meshGrade(as,1,P.map(1),ratio),meshGrade(at,1,P.map(2),ratio)}; end
    return
end
[~,~,whyC] = meshAttractCut(P); [~,~,whyP] = meshAttractPts(P); why = [whyC whyP];
if isempty(why), return; end
hm = P.tri(1); hs = hm/ratio; L4 = max(P.a,P.b)/4; [X,Y] = ndgrid(0:hm/2:P.a,0:hm/2:P.b); X = X(:); Y = Y(:);
P.triField = [X Y hs + (hm - hs)*min(1,featureDist(P,X,Y)/L4)];   % radial distance to the features (X65; the lines through them before)
end
