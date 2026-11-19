function secOn = secantMode(P,amode,isR)
% Module: plate (private)  |  used by: solveMode
% nonlinear in-plane shear (P.sec, roadmap E9) for the static analysis; natural frequencies and buckling keep the initial stiffness.
% Refused with the zigzag theory and transient analysis (not combined yet); with large deflection the static path of plateNLSolve takes it (X43)
secOn = isfield(P,'sec') && ~isempty(P.sec);
if secOn && (isR || strcmp(amode,'transient'))
    error('plateSolve:secant','Nonlinear in-plane shear in the plate works with the static analysis (first-order shear theory, with or without large deflection) only: switch the zigzag theory or the transient analysis off, or option 7 off.');
end
secOn = secOn && strcmp(amode,'static');
end
