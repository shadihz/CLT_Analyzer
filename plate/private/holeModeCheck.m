function holeModeCheck(P)
% Module: plate (private)  |  used by: plateSolveHole
% the mapped hole / notch mesh: static analysis and first-order shear theory only
if isfield(P,'analysis') && ~strcmp(P.analysis,'static'), error('plateSolveHole:analysis','The mapped hole mesh supports the static analysis only.'); end
if isfield(P,'theory') && strcmpi(P.theory,'rzt'), error('plateSolve:theory','The refined zigzag theory (RZT) works on the rectangular grid mesh only, not on the exact hole / notch mesh or the four-sided plate: switch the exact mesh off or choose first-order shear (FSDT).'); end
end
