function [o,nBad] = modelPlateText(m,pr,cvLast,view)
% MODELPLATETEXT  report lines of a plate analysis pr (modelPlateSolve) of model m (plan W2b S4a: port of the old GUI's
% showPlateText with its pt* blocks, showEigenText and convText). cvLast = the last convergence study (pr of kind 'convergence'
% or []): the accuracy report uses it when it was run on the same plate input. view.field / .ply / .surf = the shown field of the
% worst-element list (default: failure index, critical ply, bottom surface). nBad = result types not validated (resultEvidence).
% Module: gui (public)  |  used by: plateSolveCb, plateKeep, validation
if nargin < 4 || isempty(view), view = struct('field',1,'ply',0,'surf',1); end
nBad = 0;
switch pr.kind
    case {'modal','buckle'}, o = plateEigenText(m,pr); return
    case 'convergence',      o = plateConvText(pr.cv); return
end
if isfield(pr,'zone') && ~isempty(pr.zone), o = plateZoneText(m,pr); return; end   % laminate zones (X33)
r = m.res; c = struct('R',r.R,'L',r.L,'M',r.M,'F',r.F,'p',m.plate,'P',pr.P,'mi',pr.mi,'lin',pr.lin,'resLin',pr.resLin,'ff',pr.ff,'view',view,'cv',[]);
if ~isempty(cvLast) && isequaln(cvLast.P,pr.P), c.cv = cvLast.cv; end      % a convergence study counts only for the model it was run on
Res = pr.Res; Rec = pr.Rec;
if isfield(Res,'quad') && Res.quad, o = ptQuadHeader(c,Res,Rec); else, o = ptGridHeader(c,Res); end
T = {'5/6 (sandwich cores: equilibrium)','equilibrium (cylindrical bending)','ABAQUS rule (Theory Guide 3.6.8)','3-D matched (exact in cylindrical bending at the plate''s side / h)'};
o{end+1} = sprintf('Transverse shear stiffness: %s, K11 %.5g, K22 %.5g, K12 %.4g N/mm',T{strcmp({'k','equilibrium','abaqus','3d'},c.p.eqShear)},c.P.As(1,1),c.P.As(2,2),c.P.As(1,2));
o = [o ptResponse(c,Res) ptSecant(Res)];
[oF,fm,ie,sm,is] = ptFailMax(c,Rec); o = [o oF ptFirstPly(c,Res,Rec,sm,is) ptFailWarn(c,fm)];
[oW,id] = ptWorst(c,Res,Rec,ie); o = [o oW {''} ptAccuracy(c,Res,Rec,ie,id) ptReactions(Res) ptSandwich(c,Rec)];
[oN,nBad] = ptNotchEvidence(c,Res,Rec); o = [o oN];
end
