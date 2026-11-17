function R = doeStudy(M,L,loads,H,F,factors,type,opt)
% DOESTUDY  designed experiment on the laminate (roadmap X29): several inputs varied together, their effects and interactions, and a
%   response surface of one output.
%   R = doeStudy(M,L,loads,H,F,factors,type,opt)  factors: struct array with the fields of paramStudy's par (kind 'angle', 'thick',
%   'mat', 'load', 'T', 'M'; plies, mat, prop, comp) plus lo and hi (physical): coded -1 / +1 = lo / hi, linear in between (axial points
%   of a rotatable CCD lie outside). type, opt.nc and opt.alpha as doeDesign. opt.out = output fitted ('Ex' 'Ey' 'Gxy' 'nuxy' 'fpf'
%   'ult', default 'fpf'), opt.model (rsFit; default 'interaction' for 'full2', else 'quadratic'), opt.log = true fits ln(output).
%   opt is passed on to progressiveFailure (e.g. opt.ro), as in paramStudy.
%   R: coded (runs x k), x (physical), out (runs x 7: Ex Ey Gxy nuxy fpf ult firstPly), runs (table: factors A, B, ... then the outputs),
%   names (factor labels), fit (rsFit of the output), best (run with the largest output: coded, x, value).
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): doeCheck (studyParCheck), doeOptions, studyApply, studyCase; doeDesign, rsFit.
if nargin < 8, opt = struct(); end
if ~isstruct(factors) || ~all(isfield(factors,{'kind','lo','hi'})), error('doeStudy:factors','Each factor needs kind, lo and hi.'); end
k = numel(factors); D = doeDesign(k,type,opt); lo = [factors.lo]; hi = [factors.hi]; x = lo.*(1 - D)/2 + hi.*(1 + D)/2;   % lo and hi exactly at -1, +1
doeCheck(factors,M,numel(L.t),x); [j,mdl,lg] = doeOptions(opt,type);
out = zeros(size(D,1),7);
for r = 1:size(D,1)
    Mk = M; Lk = L; ldk = loads; Hk = H;
    for f = 1:k, [Mk,Lk,ldk,Hk] = studyApply(Mk,Lk,ldk,Hk,factors(f),x(r,f)); end
    out(r,:) = studyCase(Mk,Lk,ldk,Hk,F,opt);
end
y = out(:,j); if lg, y = log(y); end
R.fit = rsFit(D,y,mdl); [~,ib] = max(out(:,j)); R.best = struct('coded',D(ib,:),'x',x(ib,:),'value',out(ib,j));
R.coded = D; R.x = x; R.out = out; L0 = cellstr(char('A' + (0:k-1))')';
R.names = arrayfun(@(p) strtrim(sprintf('%s %s %s',p.kind,p.prop,num2str([p.mat(:)' p.plies(:)' p.comp(:)']))),factors,'UniformOutput',false);
R.runs = [array2table(x,'VariableNames',L0) array2table(out,'VariableNames',{'Ex','Ey','Gxy','nuxy','fpf','ult','firstPly'})];
end
