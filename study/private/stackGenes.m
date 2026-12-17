function [p,A,Gn,toPly] = stackGenes(M,mat,opt)
% Module: study (private)  |  used by: stackSearch
% the genome of stackSearch (roadmap X34): single plies (one gene per ply, A = number of angles) or symmetric 2-ply stacks (one
% gene per stack of the half, mirrored); p the evaluator data (stackPrep) of the distinct angles; toPly(G): genomes -> ply angle
% indices into p.ang, bottom ply first
if opt.single
    ang = opt.angles; A = numel(ang); Gn = opt.plies; toPly = @(G) G;
else
    st = opt.stacks; ang = unique(st(:))'; A = size(st,1); Gn = opt.plies/4; [~,ix] = ismember(st,ang);
    toPly = @(G) stackMirror(ix,G);
end
p = stackPrep(M,mat,ang,opt.t);
end
