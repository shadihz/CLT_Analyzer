function [u,Fd] = nmDead(o,U0,Ks)
% Module: plate (private)  |  used by: plateNewmark
% dead load of the transient (roadmap X105): the weight o.Fw on the free DOF (zeros without it) and the start state, U0 plus the static
% deflection under the weight (Ks = K with the tiny mass shift of the static reference: in-plane rigid modes carry no weight).
% shortcut: with large deflection the start is the linear static state, so a heavy plate starts with a small swing; solve the
% nonlinear static state first when a case needs it
Fd = zeros(size(U0)); u = U0; if ~isfield(o,'Fw') || ~any(o.Fw), return; end
Fd = o.Fw; u = U0 + Ks\Fd;
end
