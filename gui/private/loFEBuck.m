function lam = loFEBuck(m)
% LOFEBUCK  buckling factor of the plate model m (roadmap X32b); Inf when its loads put no part of it in compression or shear.
% Module: gui (private)  |  used by: modelLayupFE
try
    lam = modelPlateSolve(m,'buckle').eig.val(1);
catch ME
    if ~startsWith(ME.message,{'No buckling mode','No in-plane prestress'}), rethrow(ME); end
    lam = Inf;
end
end
