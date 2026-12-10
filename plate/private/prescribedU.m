function [U0,warn] = prescribedU(cons,fixed,owner,consFn,secOn)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% prescribed displacement (roadmap X96) on the fixed DOF: the value disp(component) of the owning row (the owner rule decides at a
% shared node); warn names rows whose moved DOF another row holds at a different value. consFn(cs) = [fixed, owner] of the rows cs.
% secOn: nonlinear in-plane shear requested (refused with a nonzero prescribed displacement: its secant passes do not take it)
U0 = zeros(numel(fixed),1); warn = {};
if ~isfield(cons,'disp'), return; end
U0 = consOwnVal(cons,fixed,owner);
if secOn && any(U0), error('plateSolve:prescribedSecant','A prescribed (rigid edge) displacement is not available with nonlinear in-plane shear yet: set the displacement to 0 or switch the nonlinear shear off.'); end
for c = find(arrayfun(@(s) any(s.disp ~= 0),cons))
    o = [1:c-1 c+1:numel(cons)]; [fc,oc] = consFixOwn(consFn,cons(c)); [fo,oo] = consFixOwn(consFn,cons(o));
    k = find(fc & fo); vo = consOwnVal(cons(o),fo,oo); vc = consOwnVal(cons(c),fc,oc);
    if any(abs(vo(k) - vc(k)) > 1e-12)
        warn{end+1} = sprintf('C%d: a node it moves is also held by another support with a different prescribed value; the first row wins.',cons(c).row); %#ok<AGROW>
    end
end
end
