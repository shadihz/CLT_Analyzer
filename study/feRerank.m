function R = feRerank(stacks,K,fcn,obj,cf)
% FERERANK  second stage of a layup optimisation (roadmap X32b): the first K candidate layups (cell of ply stacks, best closed form
%   first) evaluated by fcn(stack) -> [buckling factor, first-ply factor] on a finer model (the FE plate) and ranked by objective obj
%   ('buckling', 'failure' or 'both' = the smaller of the two). cf: closed-form objective of every candidate (K + 1 or more: the
%   (K + 1)-th is the best design not re-ranked). R: fe (K x 2), obj (FE objective), cf, order (candidates by FE objective, best
%   first), rank (FE rank of each candidate), cfNext, bounded (the FE best is not below cfNext: where the closed form bounds the FE
%   value from above, no design outside the K can beat it).
% Module: study (public)  |  used by: <GUI>, validation
if ~(isscalar(K) && K >= 1 && K == round(K)), error('feRerank:K','Re-rank on the plate model: K must be a whole number of 1 or more.'); end
c = find(strcmp(obj,{'buckling','failure','both'}));
if isempty(c), error('feRerank:objective','Re-rank on the plate model takes the buckling, failure or combined objective (not ''%s'').',obj); end
K = min(K,numel(stacks)); fe = zeros(K,2);
for k = 1:K, fe(k,:) = fcn(stacks{k}); end
o = [fe min(fe,[],2)]; o = o(:,c); [~,order] = sort(o,'descend'); rk = zeros(K,1); rk(order) = 1:K;
cfNext = NaN; if numel(cf) > K, cfNext = cf(K+1); end
R = struct('fe',fe,'obj',o,'cf',cf(1:K),'order',order,'rank',rk,'cfNext',cfNext,'bounded',max(o) >= cfNext,'boundable',false);
end
