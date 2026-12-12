function mesh = nlShapeW0(P,mesh,edof)
% Module: plate (private)  |  used by: nlImperfection
% initial (stress-free) shape P.nlin.w0 of a large-deflection solve, one value per node in the node order of the result (roadmap X91:
% shallow arches and panels, which have no buckling mode for the X79 imperfection): mesh.w0 and mesh.D0 as nlImperfection sets them.
% Unchanged without w0 and for modal / buckling analyses; refused together with an imperfection (P.nlin.imp) and with a wrong size
w0 = []; an = 'static';
if isfield(P,'nlin') && isfield(P.nlin,'w0'), w0 = P.nlin.w0(:); end
if isfield(P,'analysis'), an = P.analysis; end
if isempty(w0) || any(strcmp(an,{'modal','buckle'})), return; end
n = max(edof(:))/5;
if impWanted(P), error('plateSolve:w0','Give either the initial shape w0 or the imperfection amplitude, not both.'); end
if numel(w0) ~= n || any(~isfinite(w0)), error('plateSolve:w0','The initial shape w0 needs one finite value per node (%d nodes, %d values given).',n,numel(w0)); end
U = zeros(5*n,1); U(3:5:end) = w0; mesh.w0 = w0; mesh.D0 = edofU(U,edof);
end
