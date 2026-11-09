function [C,C0,ev,knee] = pfRatio(loads,R,C0,ev,knee,lam)
% Module: failure (private)  |  used by: progressiveFailure
% compliance C along the load path, stiffness ratio C0/C written to the newest events, knee = first drop by more than 5 percent
C = loads'*R.abd*loads; if isempty(C0), C0 = C; end
ratio = C0/C; ev(isnan(ev(:,4)),4) = ratio;
if isnan(knee) && ratio < 0.95, knee = lam; end
end
