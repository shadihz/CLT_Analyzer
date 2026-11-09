function secOn = secantMode(P,amode,isR,nlin)
% Module: plate (private)  |  used by: solveMode
% nonlinear in-plane shear (P.sec, roadmap E9) for the static analysis; natural frequencies and buckling keep the initial stiffness.
% Refused with large deflection, the zigzag theory and transient analysis (not combined yet)
secOn = isfield(P,'sec') && ~isempty(P.sec);
if secOn && (nlin || isR || strcmp(amode,'transient'))
    error('plateSolve:secant','Nonlinear in-plane shear in the plate works with the linear static analysis (first-order shear theory) only: switch large deflection, the zigzag theory or the transient analysis off, or option 7 off.');
end
secOn = secOn && strcmp(amode,'static');
end
