function [asmF,strF] = nlAssembler(mesh,opt)
% Module: plate (private)  |  used by: plateNLSolve
% internal force / tangent and centroid strain functions of the large-deflection solve: 4-node rectangles (plateNLAssemble), the
% quadrilateral mesh of plateSolveQ (mesh.pre holds the element geometry) or 4-node rectangles with nonlinear in-plane shear (opt.sec, X43)
asmF = @plateNLAssemble; strF = @plateNLStrain;
if isfield(mesh,'pre'), asmF = @plateNLAssembleQ; strF = @plateNLStrainQ; end
if isfield(opt,'sec'), asmF = @(U,m,A,s,a,e) plateNLAssemble(U,m,A,s,a,e,opt.sec); end
end
