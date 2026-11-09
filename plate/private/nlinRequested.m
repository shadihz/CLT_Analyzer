function on = nlinRequested(P)
% Module: plate (private)  |  used by: solveMode
% true when the input asks for the large-deflection (von Karman) analysis: P.nlin.on
on = isfield(P,'nlin') && ~isempty(P.nlin) && isfield(P.nlin,'on') && P.nlin.on;
end
