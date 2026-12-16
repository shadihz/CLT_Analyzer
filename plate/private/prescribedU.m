function [U0,warn] = prescribedU(cons,fixed,owner,consFn)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% prescribed displacement (roadmap X96) on the fixed DOF: the value disp(component) of the owning row (the owner rule decides at a
% shared node); warn names rows whose moved DOF another row holds at a different value. consFn(cs) = [fixed, owner] of the rows cs.
% With nonlinear in-plane shear every secant pass takes it (roadmap X99)
U0 = zeros(numel(fixed),1); warn = {};
if ~isfield(cons,'disp'), return; end
U0 = consOwnVal(cons,fixed,owner);
for c = find(arrayfun(@(s) any(s.disp ~= 0),cons))
    o = [1:c-1 c+1:numel(cons)]; [fc,oc] = consFixOwn(consFn,cons(c)); [fo,oo] = consFixOwn(consFn,cons(o));
    k = find(fc & fo); vo = consOwnVal(cons(o),fo,oo); vc = consOwnVal(cons(c),fc,oc);
    if any(abs(vo(k) - vc(k)) > 1e-12)
        warn{end+1} = sprintf('C%d: a node it moves is also held by another support with a different prescribed value; the first row wins.',cons(c).row); %#ok<AGROW>
    end
end
end
