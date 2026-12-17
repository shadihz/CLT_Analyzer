function r = loRerank(m,r)
% LORERANK  re-rank the designs of a layup optimisation on the plate model (roadmap X32b, m.lo.feOn, K = m.lo.feK): the first K
% designs of r solved by modelLayupFE, ranked by the FE objective (feRerank); the table keeps the K designs in FE order with the
% columns FE buckling factor, FE failure factor, closed-form rank; r.fe, r.row2cand (table row -> candidate).
% Module: gui (private)  |  used by: modelLayupOpt
o = struct('buckling','buckling','failure','failure','both','both','minplies','both','ddStrength','failure','ddPlies','both','stiffness','stiffness');
obj = o.(m.lo.obj); n = size(r.data,1); C = arrayfun(@(k) r.full(k,1:r.np(k)),(1:n)','UniformOutput',false);
lb = cell2mat(r.data(:,4)); lf = cell2mat(r.data(:,5)); cf = [lb lf min(lb,lf)];
c = find(strcmp(obj,{'buckling','failure','both'})); if isempty(c), c = 1; end
R = feRerank(C,m.lo.feK,@(s) modelLayupFE(m,s),obj,cf(:,c)); K = numel(R.obj);
R.boundable = loBoundable(m.plate); R.bounded = R.boundable && R.bounded;
r.fe = R; r.row2cand = R.order;
r.data = [r.data(R.order,:) num2cell(R.fe(R.order,1)) num2cell(R.fe(R.order,2)) num2cell(R.order)];
r.data(:,1) = arrayfun(@(j) sprintf('%d',j),(1:K)','UniformOutput',false);
b = 'no bound (supports other than simply supported, cutouts or laminate zones: the closed form does not bound the plate)';
if R.boundable, b = ternary(R.bounded,'proven: no design outside them can beat the best','NOT proven: a design outside them might be better (raise K)'); end
r.msg = sprintf('%s Re-ranked on the plate model (%d designs, laminate loads as edge loads): best is closed-form rank %d, FE objective %.4g; %s.',r.msg,K,R.order(1),R.obj(R.order(1)),b);
s = r.full(R.order(1),1:r.np(R.order(1))); r.plot = struct('full',s,'crit',NaN,'title',sprintf('Best on the plate model (%d plies): FE objective %.4g',numel(s),R.obj(R.order(1))));
end
