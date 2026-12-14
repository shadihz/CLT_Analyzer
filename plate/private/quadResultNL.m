function Res = quadResultNL(Res,PQ,nlOn,nlinfo,sec)
% Module: plate (private)  |  used by: plateSolveQ
% nonlinear fields of a general-mesh result: Res.nl and Res.e6c (centre strains with the von Karman term) after large deflection, and
% Res.secant (nonlinear in-plane shear: sec of the linear fixed point of quadSecant, or nlSecant of every Newton step; roadmap X44),
% Res.w0 (initial imperfection, X79); the small-strain range warning (nlStrainWarn, X83). A transient has no load history, so no Res.nl
% (as on the grid; X87: Res.nl = [] stopped plateFailureLoad)
if nlOn, if ~isempty(nlinfo), Res.nl = nlinfo; end; Res.e6c = plateNLStrainQ(edofU(Res.U,Res.edof),Res.mesh); sec = nlSecant(PQ,nlinfo); Res.warn = nlStrainWarn(Res.warn,Res.e6c,isfield(Res.mesh,'green')); end
if ~isempty(sec), Res.secant = sec; end
if isfield(Res.mesh,'w0'), Res.w0 = Res.mesh.w0; end   % initial imperfection (X79)
end
