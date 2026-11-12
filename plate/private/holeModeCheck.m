function holeModeCheck(P)
% Module: plate (private)  |  used by: plateSolveHole
% the mapped hole / notch mesh: first-order shear theory only
if isfield(P,'theory') && strcmpi(P.theory,'rzt'), error('plateSolve:theory','The refined zigzag theory (RZT) works on the rectangular grid mesh only, not on the exact hole / notch mesh or the four-sided plate: switch the exact mesh off or choose first-order shear (FSDT).'); end
end
