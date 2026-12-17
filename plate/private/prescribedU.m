function [U0,warn] = prescribedU(cons,fixed,owner,consFn)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% prescribed displacement (roadmap X96) on the fixed DOF: the value disp(component) of the owning row (the owner rule decides at a
% shared node), except that a nonzero value wins over a plain support (value 0) holding the same DOF (roadmap X99: order-free;
% warn names those rows); two rows with different nonzero values at one DOF are refused (prescribedClash). consFn(cs) = [fixed,
% owner] of the rows cs. With nonlinear in-plane shear every secant pass takes it (roadmap X99)
U0 = zeros(numel(fixed),1); warn = {};
if ~isfield(cons,'disp'), return; end
U0 = consOwnVal(cons,fixed,owner); mv = find(arrayfun(@(s) any(s.disp),cons));
prescribedClash(consFn,cons,mv);
for c = mv
    o = [1:c-1 c+1:numel(cons)]; [fc,oc] = consFixOwn(consFn,cons(c)); [fo,oo] = consFixOwn(consFn,cons(o));
    vo = consOwnVal(cons(o),fo,oo); vc = consOwnVal(cons(c),fc,oc); k = fc & fo & vc ~= 0 & abs(vo - vc) > 1e-12;
    if ~any(k), continue; end
    U0(k) = vc(k);
    warn{end+1} = sprintf('C%d: a node it moves is also held by another support at value 0; the moved (prescribed) value is taken.',cons(c).row); %#ok<AGROW>
end
end
