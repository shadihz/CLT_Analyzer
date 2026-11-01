function E = plateBoundary(Res)
% PLATEBOUNDARY  free boundary edges of the active mesh: outer outline plus the outlines of cutouts (roadmap C1).
%   E = plateBoundary(Res)  ->  [n1 n2] node numbers (index into Res.X(:)), one row per edge that belongs to exactly one
%   active element. Used to draw the undeformed outline over the deformed shape.
% Module: plate (public)  |  used by: <GUI>
nd = Res.nodes;
if isfield(Res,'active'), nd = nd(logical(Res.active(:)),:); end
ed = sort([nd(:,[1 2]); nd(:,[2 3]); nd(:,[3 4]); nd(:,[4 1])],2);
[u,~,ic] = unique(ed,'rows'); cnt = accumarray(ic,1);
E = u(cnt == 1,:);
end
