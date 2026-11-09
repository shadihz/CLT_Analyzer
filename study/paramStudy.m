function T = paramStudy(M,L,loads,H,F,par,values,opt)
% PARAMSTUDY  vary one input over a list of values (roadmap F2 stage A); everything else as given.
%   T = paramStudy(M,L,loads,H,F,par,values,opt)  par.kind:
%     'angle' plies par.plies get the angle value, each keeping its sign (a +-45 group becomes +-value)
%     'thick' plies par.plies get the thickness value [mm]
%     'mat'   property par.prop (e.g. 'E1', 'Xt') of material row par.mat
%     'load'  load component par.comp (1..6 = Nx Ny Nxy Mx My Mxy)
%     'T', 'M' service temperature [C] or moisture [%] (switches the environment on)
%   opt is passed to progressiveFailure (e.g. opt.ro, nonlinear shear). T: table value, Ex, Ey, Gxy, nuxy, fpf, ult, firstPly
%   (fpf and ult are load factors on the loads, firstPly the first ply to fail).
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): studyParCheck (studyPliesCheck, studyMatCheck), studyApply, studyCase.
if nargin < 8, opt = struct(); end
if ~isstruct(par) || ~isfield(par,'kind'), error('paramStudy:par','par.kind is missing.'); end
if isempty(values) || ~isnumeric(values), error('paramStudy:par','No values to study.'); end
studyParCheck(par,M,numel(L.t));
values = values(:); out = zeros(numel(values),7);
for k = 1:numel(values)
    [Mk,Lk,ldk,Hk] = studyApply(M,L,loads,H,par,values(k));
    out(k,:) = studyCase(Mk,Lk,ldk,Hk,F,opt);
end
T = array2table([values out],'VariableNames',{'value','Ex','Ey','Gxy','nuxy','fpf','ult','firstPly'});
end
