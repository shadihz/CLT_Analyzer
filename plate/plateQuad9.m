function m = plateQuad9(m)
% PLATEQUAD9  9-node version of a 4-node quadrilateral mesh (roadmap B5): a node at the middle of every element edge (shared by the
% neighbours) and at every element centre. m.quads stays the corner connectivity (plots, gradients, probes); m.elems (E x 9) is the
% element connectivity (corners, mid-sides 5-8, centre 9), m.type = 'quad9', m.edges the boundary-capable sub-edges, m.cedges /
% m.cmid the corner edges and their mid-side node. Edges are straight (curved boundaries stay chords: ROADMAP X48).
% Module: plate (public)  |  used by: plateSolveHole, plateSolveSkew, <GUI>, validation
if isfield(m,'type') && strcmp(m.type,'quad9'), return; end
Q = m.quads; E = size(Q,1); nn = m.nn;
ce = [Q(:,[1 2]); Q(:,[2 3]); Q(:,[3 4]); Q(:,[4 1])];
[m.cedges,~,ic] = unique(sort(ce,2),'rows'); K = size(m.cedges,1);
m.cmid = nn + (1:K)'; Xm = (m.X(m.cedges(:,1),:) + m.X(m.cedges(:,2),:))/2;
mid = reshape(m.cmid(ic),E,4); cen = nn + K + (1:E)'; Xc = [mean(reshape(m.X(Q,1),E,4),2) mean(reshape(m.X(Q,2),E,4),2)];
m.X = [m.X; Xm; Xc]; m.nn = size(m.X,1); m.elems = [Q mid cen]; m.type = 'quad9';
m.edges = sort([m.cedges(:,1) m.cmid; m.cmid m.cedges(:,2)],2);
end
