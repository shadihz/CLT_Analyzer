function o = quadNLopt(PQ,T,edof,useT)
% Module: plate (private)  |  used by: quadSolve
% options of the large-deflection solve on a general mesh: PQ.nlin plus the secant law of nonlinear in-plane shear (sec, X44) and, with
% constraints in edge frames (useT, X80), the frame T (U = T Up) and its element blocks TE (ne x ne x E) for the centre strains
o = PQ.nlin; if isfield(PQ,'sec') && ~isempty(PQ.sec), o.sec = secantLaw(PQ.sec); end
if ~useT, return; end
[E,ne] = size(edof); o.T = T; o.TE = zeros(ne,ne,E);
for e = 1:E, o.TE(:,:,e) = full(T(edof(e,:),edof(e,:))); end
end
