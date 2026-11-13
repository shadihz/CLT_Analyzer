function adaptPointCheck(P,kind)
% Module: plate (private)  |  used by: plateMeshAdaptQ
% the adapted four-sided plate (kind 2) and hole mesh (kind 3) move their nodes, so a point support must sit at a corner of the
% plate (always a node); the free outline (kind 1) makes every point support a node of each round (plateSolveTri)
c = P.cons; if ~isempty(c), c = c([c.x1] == [c.x2] & [c.y1] == [c.y2]); end
if kind ~= 3 || isempty(c), return; end   % free outline: nodes (plateSolveTri); four-sided plate: lines through the point (stPoints, X62)
xy = [[c.x1]' [c.y1]'];
C = [0 0; P.a 0; P.a P.b; 0 P.b];
if any(min(hypot(xy(:,1) - C(:,1)',xy(:,2) - C(:,2)'),[],2) > 1e-9*max(P.a,P.b))
    error('plateMeshAdaptQ:point',['A point support away from the plate corners moves off the nodes of the adapted mesh: ' ...
        'use the manual mesh, put the support at a corner, or use the free outline or the four-sided plate (they keep point supports as nodes).']);
end
end
