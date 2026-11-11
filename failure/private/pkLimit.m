function [hit,fr,cause] = pkLimit(q0,q,st,o)
% Module: failure (private)  |  used by: puckDamage
% final-failure limits of Puck and Schuermann 2002 between two load steps: fibre failure (effort q(2) = 1), ply shear strain q(3) =
% o.gmax (their 20 percent), wedge effect of a mode C fracture (unless o.wedgeStop is false). q0 = the values of the step before; fr = fraction of the step at which
% the first limit is reached (linear interpolation; the wedge counts at the end of the step)
c = [inf inf inf]; lin = @(a,b,lim) min(max((lim - a)/(b - a),0),1);
if q(2) >= 1, c(1) = lin(q0(2),q(2),1); end
if q(3) >= o.gmax, c(2) = lin(q0(3),q(3),o.gmax); end
if st.wedge && o.wedgeStop, c(3) = 1; end
[fr,i] = min(c); hit = isfinite(fr); names = {'fibre failure','shear deformation','wedge effect','no failure found'};
cause = names{hit*i + ~hit*4};
end
