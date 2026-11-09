function [xs0,ys0] = convBaseLines(P)
% Module: plate (private)  |  used by: plateConvergence
% node lines of the base mesh: the given (graded) ones or uniform
if isfield(P,'xs') && ~isempty(P.xs), xs0 = P.xs(:)'; else, xs0 = linspace(0,P.a,P.nx+1); end
if isfield(P,'ys') && ~isempty(P.ys), ys0 = P.ys(:)'; else, ys0 = linspace(0,P.b,P.ny+1); end
end
