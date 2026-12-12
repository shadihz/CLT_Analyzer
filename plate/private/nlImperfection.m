function mesh = nlImperfection(P,mesh,edof,modeFn)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% initial geometric imperfection of a large-deflection solve (roadmap X79): P.nlin.imp = max |w0| [mm] of the lowest linear buckling
% mode of the same plate and loads (modeFn(Pb) = its w, Pb = P as a buckling analysis without large deflection and nonlinear shear),
% largest value positive. Adds mesh.w0 (nodal) and mesh.D0 (element DOF vectors, w entries only); unchanged without an imperfection
% and for modal / buckling analyses (impWanted). Refused without a buckling mode (no in-plane compression). Also marks finite membrane
% strain (P.nlin.green true, roadmap X86) as mesh.green, which the large-deflection assemblers read (every analysis).
if isfield(P,'nlin') && isfield(P.nlin,'green') && isequal(P.nlin.green,true), mesh.green = true; end
mesh = nlShapeW0(P,mesh,edof); if isfield(mesh,'w0'), return; end   % a given initial shape instead (X91)
if ~impWanted(P), return; end
Pb = rmfield(P,intersect(fieldnames(P),{'nlin','sec'})); Pb.analysis = 'buckle'; Pb.nmodes = 1;
try, w = modeFn(Pb); w = w(:); w(isnan(w)) = 0; [~,i] = max(abs(w)); assert(~isempty(i),'no buckling mode'); catch ME
    error('plateSolve:imperfection','The initial imperfection is the lowest buckling mode of the load case, which needs an in-plane compressive load (%s).',ME.message);
end
mesh.w0 = w*sign(w(i))*P.nlin.imp/abs(w(i)); U0 = zeros(5*numel(w),1); U0(3:5:end) = mesh.w0; mesh.D0 = edofU(U0,edof);
end
