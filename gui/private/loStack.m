function r = loStack(m,F)
% LOSTACK  layup optimisation with bending moments or single plies (roadmap X34): study/stackSearch on the laminate loads (moments
% included), the plies of the Plies field, the allowed angles (single plies: each theta as +theta and -theta; otherwise symmetric
% 2-ply stacks 0_2, 90_2, +-theta), the balanced option; exhaustive up to 1e5 designs (proven), above it a genetic algorithm. r as
% modelLayupOpt's (full stacks in r.full, unsymmetric allowed).
% Module: gui (private)  |  used by: modelLayupOpt
s = m.lo; e = m.res; n = str2double(strtok(s.plies)); a = str2double(strsplit(strtrim(s.ang)));
if isnan(n) || any(isnan(a)), error('Plies and allowed angles must be numbers.'); end
if ~any(strcmp(s.obj,{'failure','buckling','both'})), error('stackSearch:objective','With moments or single plies the objective is buckling, failure or the smaller of the two.'); end
a = unique(abs(a)); st = [a(:) -a(:)]; st(ismember(a,[0 90]),2) = a(ismember(a,[0 90]));
o = struct('plies',n,'single',s.single,'balanced',s.balanced,'objective',s.obj,'sf',s.sf,'t',s.t,'mn',s.mn, ...
    'top',max(10,s.feOn*(s.feK + 1)),'angles',unique([a -a(~ismember(a,[0 90]))]),'stacks',st);
O = stackSearch(e.M,s.mat,struct('a',m.plate.a,'b',m.plate.b),m.loads(:),F,o); k = (1:size(O.designs,1))';
lb = O.lam/s.sf; lf = O.R/s.sf; gov = repmat({'failure'},numel(k),1); gov(lb < lf) = {'buckling'};
r = struct('designs',[],'mat',s.mat,'t',s.t,'sig',{loSig(m)},'ok',true,'full',O.designs,'np',repmat(n,numel(k),1), ...
    'data',{[arrayfun(@(j) sprintf('%d',j),k,'UniformOutput',false) arrayfun(@(j) strtrim(sprintf('%g ',O.designs(j,:))),k,'UniformOutput',false) ...
    num2cell(O.obj) num2cell(lb) num2cell(lf) gov repmat({NaN},numel(k),6) repmat({''},numel(k),2)]});
pf = sprintf('proven optimum (all %d designs evaluated)',O.evaluated);
if ~O.proven, pf = sprintf('genetic algorithm, NOT proven: %d of %d runs end at the best (runs %.4g to %.4g)',O.agree,numel(O.runs),min(O.runs),max(O.runs)); end
r.msg = sprintf('Layup optimisation (%s, moments and coupling included): %d plies, %s. Buckling: simply supported, Galerkin with D* = D - B A^-1 B.', ...
    ternary(s.single,'single plies','symmetric stacks'),n,pf);
r.plot = struct('full',O.designs(1,:),'crit',NaN,'title',sprintf('Best design, %d plies: objective %.4g',n,O.obj(1)));
end
