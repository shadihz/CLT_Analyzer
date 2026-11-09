function cv = convergenceTargets(cv,r)
% Module: plate (private)  |  used by: plateConvergence, plateHoleConvergence
% Richardson estimate of each quantity of a convergence study (refinement ratio r) against its target (global 2 %, local 5 %);
% passed: converged within the target, or oscillating within it (a small wobble)
nq = size(cv.val,1); cv.est = repmat(richardsonEstimate([1 2 3],2),nq,1); cv.target = zeros(nq,1); cv.pass = false(nq,1);
for q = 1:nq
    cv.est(q) = richardsonEstimate(cv.val(q,:),r);
    cv.target(q) = 0.02; if strcmp(cv.kind{q},'local'), cv.target(q) = 0.05; end
    cv.pass(q) = (cv.est(q).ok && cv.est(q).err <= cv.target(q) && isempty(cv.est(q).msg)) || ...
        (strcmp(cv.est(q).status,'oscillating') && cv.est(q).bound <= cv.target(q));
end
end
