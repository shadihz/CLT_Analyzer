function P = stackMirror(ix,G)
% Module: study (private)  |  used by: stackGenes
% symmetric laminates from stack genomes (roadmap X34): half = the stacks of G (rows) in order, bottom first, then mirrored
h = zeros(size(G,1),2*size(G,2));
for j = 1:size(G,2), h(:,2*j-1:2*j) = ix(G(:,j),:); end
P = [h fliplr(h)];
end
