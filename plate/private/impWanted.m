function on = impWanted(P)
% Module: plate (private)  |  used by: nlImperfection
% true when P asks for an initial imperfection (P.nlin.imp > 0) in a static large-deflection solve (roadmap X79); false without one
% and for modal / buckling analyses (linear: not used); refused without large deflection or with transient analysis
on = isfield(P,'nlin') && isfield(P.nlin,'imp') && ~isempty(P.nlin.imp) && P.nlin.imp ~= 0;
an = 'static'; if isfield(P,'analysis'), an = P.analysis; end
on = on && ~any(strcmp(an,{'modal','buckle'}));
if on && (~nlinRequested(P) || strcmp(an,'transient'))
    error('plateSolve:imperfection','An initial imperfection needs the static large-deflection analysis: switch large deflection on and the transient analysis off, or set the imperfection to 0.');
end
end
