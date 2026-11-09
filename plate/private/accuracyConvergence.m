function L = accuracyConvergence(L,cv)
% Module: plate (private)  |  used by: plateAccuracy, plateAccuracyQ
% report lines of the convergence study cv (plateConvergence): per quantity the deviation of the current mesh from the extrapolated
% value against its target, or that the values oscillate or did not converge; a hint when no study was run
if isempty(cv)
    L{end+1} = '  - error estimate not available: press "Convergence study" on the Analysis tab (targets: global quantities 2 %, local stresses 5 %).';
else
    for q = 1:size(cv.val,1)
        e = cv.est(q);
        if e.ok
            ec = abs(cv.val(q,1) - e.fext)/abs(e.fext);
            if ec <= cv.target(q), v = 'within the target'; else, v = 'ABOVE the target, refine the mesh'; end
            L{end+1} = sprintf('  - %s: the current mesh deviates about %.2g %% from the extrapolated value (finest study mesh %.2g %%, observed order %.2f), target %.0f %% -> %s.', ...
                cv.name{q},100*ec,100*e.err,e.p,100*cv.target(q),v); %#ok<AGROW>
        elseif strcmp(e.status,'oscillating')
            if e.bound <= cv.target(q), v = 'within the target'; else, v = 'ABOVE the target'; end
            L{end+1} = sprintf('  - %s: values oscillate between the study meshes, spread %.2g %%, target %.0f %% -> %s.', ...
                cv.name{q},100*e.bound,100*cv.target(q),v); %#ok<AGROW>
        else
            L{end+1} = sprintf('  - %s: NOT converged (%s): do not quote it.',cv.name{q},e.status); %#ok<AGROW>
        end
    end
end
end
