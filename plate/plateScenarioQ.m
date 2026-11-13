function [P,why] = plateScenarioQ(P,ratio)
% PLATESCENARIOQ  scenario rules of plateMeshAdvice on the general meshes (roadmap X62).
%   [P,why] = plateScenarioQ(P,ratio)   P = GUI plate input on the free outline (P.triOn) or the four-sided plate (P.quadOn);
%   ratio = largest / smallest element (default 4). The attractors of plateMeshAdvice (holes, cutouts, notch roots, point loads and
%   supports, fixed or clamped edges) become a size field P.triField for the free outline (size hmax / ratio at the attractors,
%   growing linearly to hmax = P.tri(1) a quarter plate length away, as the grid grading) or graded parameter lines P.st for the
%   four-sided plate. why = the features graded toward (report text); nothing to grade toward: P unchanged.
% shortcut: the four-sided plate maps the attractors by their fractions of the bounding box: exact for a rectangle, approximate for a
% strongly skewed plate; map them through the inverse corner map if that matters
% Module: plate (public)  |  used by: <GUI>, validation
if nargin < 2, ratio = 4; end
[axC,ayC,whyC] = meshAttractCut(P); [axP,ayP,whyP] = meshAttractPts(P); ax = [axC; axP]; ay = [ayC; ayP]; why = [whyC whyP];
if isempty(why), return; end
if isfield(P,'triOn') && P.triOn
    hm = P.tri(1); hs = hm/ratio; L4 = max(P.a,P.b)/4; [X,Y] = ndgrid(0:hm/2:P.a,0:hm/2:P.b); X = X(:); Y = Y(:);
    d = @(v,att) min([max(att(:,1)' - v,0) + max(v - att(:,2)',0) Inf(numel(v),1)],[],2);       % distance to the nearest interval
    P.triField = [X Y hs + (hm - hs)*min(1,min(d(X,ax),d(Y,ay))/L4)];
else
    P.st = {meshGrade(ax/P.a,1,P.map(1),ratio),meshGrade(ay/P.b,1,P.map(2),ratio)};
end
end
