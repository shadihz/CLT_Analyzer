function R = monteCarlo(M,L,loads,H,F,rv,N,opt)
% MONTECARLO  first-ply (and optionally ultimate) load factor of the laminate with random inputs (roadmap F2 stage B).
%   R = monteCarlo(M,L,loads,H,F,rv,N,opt)  rv: struct array, one random input each:
%     kind 'mat' (mat, prop), 'load' (comp 1..6), 'thick' or 'angle' (plies; angles keep their signs);
%     dist 'normal' | 'lognormal' (mean, default the current value, and cov) | 'weibull' (scale and shape, or mean and cov).
%   Inputs are independent unless opt.corr is given. Normal draws of a material property or thickness that come out <= 0 are drawn
%   again (slight truncation; with correlation the whole sample is drawn again).
%   opt: corr (correlation matrix, one row per random input, roadmap F4 stage B: Gaussian copula, i.e. correlated standard normal
%   scores mapped through each input's distribution; rho is the correlation of the normal scores, exact for normal inputs; an
%   identity matrix gives the independent run), seed (default 1, private random stream), ult (true: ultimate load factor too, progressive damage, about 13 ms per sample),
%   progress (function of the done fraction, called every 50 samples on the per-sample path; returns true to stop).
%   Strength and load inputs only: stresses superposed from unit loads and one stacked failure evaluation (fast); a random modulus,
%   thickness or angle: one lamination analysis per sample. A sampled strength keeps the environmental retention of its material.
%   R: lam (first-ply load factor per sample), ult, X (samples), names, par (normal mean sd | lognormal mu sigma | weibull scale shape),
%   pof = P(lam <= 1), mean, cov, B, A (nonparametric basis values of lam, NaN if N is too small), rB, rA, drivers (correlation with lam), N.
% Module: study (public)  |  used by: <GUI>, validation
if nargin < 8, opt = struct(); end
seed = 1; if isfield(opt,'seed'), seed = opt.seed; end
doUlt = isfield(opt,'ult') && opt.ult; prog = []; if isfield(opt,'progress'), prog = opt.progress; end
bad = @(m) error('monteCarlo:rv',m); has = @(r,f) isfield(r,f) && ~isempty(r.(f));
strengths = {'Xt','Xc','Yt','Yc','S'}; ldNames = {'Nx','Ny','Nxy','Mx','My','Mxy'}; n = numel(L.t); nm = numel(M.name);
nr = numel(rv); par = zeros(nr,2); names = cell(nr,1); base = zeros(nr,1); dist = cell(nr,1); isStr = false(1,nr);
for j = 1:nr
    r = rv(j); if ~has(r,'kind'), bad('Random input without a kind.'); end
    switch r.kind
        case 'mat'
            if ~has(r,'mat') || r.mat < 1 || r.mat > nm || ~has(r,'prop') || ~isfield(M,r.prop) || numel(M.(r.prop)) ~= nm, bad('Unknown material row or property.'); end
            base(j) = M.(r.prop)(r.mat); names{j} = [M.name{r.mat} ' ' r.prop]; isStr(j) = ismember(r.prop,strengths);
        case 'load'
            if ~has(r,'comp') || ~ismember(r.comp,1:6), bad('Load component must be 1 to 6.'); end
            base(j) = loads(r.comp); names{j} = ['load ' ldNames{r.comp}];
        case {'thick','angle'}
            if ~has(r,'plies') || any(r.plies ~= round(r.plies)) || any(r.plies < 1 | r.plies > n), bad(sprintf('Plies must be numbers 1 to %d.',n)); end
            if strcmp(r.kind,'thick'), base(j) = mean(L.t(r.plies)); w = 'thickness'; else, base(j) = mean(abs(L.th(r.plies))); w = 'angle'; end
            names{j} = sprintf('%s of plies %s',w,num2str(r.plies(:)'));
        otherwise, bad(sprintf('Unknown random input kind ''%s''.',r.kind));
    end
    mu = base(j); if has(r,'mean'), mu = r.mean; end
    cv = NaN; if has(r,'cov'), cv = r.cov; end
    if ~has(r,'dist'), bad('Random input without a distribution.'); end
    dist{j} = r.dist;
    switch r.dist
        case 'normal',    if ~(cv >= 0), bad('CoV must be 0 or more.'); end, par(j,:) = [mu, cv*abs(mu)];
        case 'lognormal', if ~(cv >= 0) || mu <= 0, bad('Lognormal needs a positive mean and CoV >= 0.'); end, s = sqrt(log(1 + cv^2)); par(j,:) = [log(mu) - s^2/2, s];
        case 'weibull'
            if has(r,'shape')
                if ~(r.shape > 0) || ~has(r,'scale') || ~(r.scale > 0), bad('Weibull needs scale > 0 and shape > 0.'); end
                par(j,:) = [r.scale, r.shape];
            else
                if ~(cv >= 0) || mu <= 0, bad('Weibull needs a positive mean and CoV >= 0.'); end
                if cv == 0, k = Inf; elseif cv < 1e-3, k = pi/(sqrt(6)*cv);   % asymptotic: the Gamma difference loses digits
                else, k = exp(fzero(@(lk) sqrt(gamma(1 + 2/exp(lk))/gamma(1 + 1/exp(lk))^2 - 1) - cv,[log(0.1) log(2000)])); end
                par(j,:) = [mu/gamma(1 + 1/k), k];
            end
        otherwise, bad(sprintf('Unknown distribution ''%s''.',r.dist));
    end
end
C = []; if isfield(opt,'corr'), C = opt.corr; end
if ~isempty(C)
    badC = @(m) error('monteCarlo:corr',m);
    if ~isequal(size(C),[nr nr]), badC(sprintf('The correlation matrix must be %d x %d (one row and column per random input).',nr,nr)); end
    if any(abs(C - C') > 1e-12,'all'), badC('The correlation matrix must be symmetric.'); end
    if any(abs(diag(C) - 1) > 1e-12), badC('The correlation matrix needs 1 on its diagonal.'); end
    if any(abs(C) > 1,'all'), badC('A correlation must lie between -1 and 1.'); end
    [Lc,p] = chol(C); if p > 0, badC('The correlation matrix is not positive definite (the correlations contradict each other).'); end
    if isequal(C,eye(nr)), C = []; end                                   % independent: the same stream as without opt.corr
end
st = RandStream('mt19937ar','Seed',seed); X = zeros(N,nr);
    function x = fromScores(Z)                                           % normal scores -> each input's distribution
        x = zeros(size(Z));
        for jj = 1:nr
            switch dist{jj}
                case 'normal',    x(:,jj) = par(jj,1) + par(jj,2)*Z(:,jj);
                case 'lognormal', x(:,jj) = exp(par(jj,1) + par(jj,2)*Z(:,jj));
                case 'weibull',   x(:,jj) = par(jj,1)*(-log(0.5*erfc(Z(:,jj)/sqrt(2)))).^(1/par(jj,2));   % 1 - Phi(z) = Phi(-z)
            end
        end
    end
if ~isempty(C)
    pos = strcmp(dist','normal') & ~ismember({rv.kind},{'load','angle'});   % must stay positive
    Z = randn(st,N,nr)*Lc; X = fromScores(Z); bad = any(X(:,pos) <= 0,2);
    while any(bad), Z(bad,:) = randn(st,nnz(bad),nr)*Lc; X(bad,:) = fromScores(Z(bad,:)); bad = any(X(:,pos) <= 0,2); end
end
for j = 1:nr*isempty(C)                           % independent inputs: one column after the other (runs before F4 repeat exactly)
    switch dist{j}
        case 'normal'
            x = par(j,1) + par(j,2)*randn(st,N,1);
            if ~any(strcmp(rv(j).kind,{'load','angle'}))
                while any(x <= 0), i = x <= 0; x(i) = par(j,1) + par(j,2)*randn(st,nnz(i),1); end
            end
        case 'lognormal', x = exp(par(j,1) + par(j,2)*randn(st,N,1));
        case 'weibull',   x = par(j,1)*(-log(rand(st,N,1))).^(1/par(j,2));
    end
    X(:,j) = x;
end
kinds = {rv.kind}; stiff = any(~isStr & ~strcmp(kinds,'load'));
LD = repmat(reshape(loads,1,[]),N,1);
for j = find(strcmp(kinds,'load')), LD(:,rv(j).comp) = X(:,j); end
R0 = cltAnalyze(M,L,loads,0,H); nS = size(R0.sigMm,1);
    function [Mi,Li] = sampleModel(i)
        Mi = M; Li = L;
        for jj = find(~isStr & ~strcmp(kinds,'load'))
            r = rv(jj);
            switch r.kind
                case 'mat',   Mi.(r.prop)(r.mat) = X(i,jj);
                case 'thick', Li.t(r.plies) = X(i,jj);
                case 'angle', sg = sign(L.th(r.plies)); sg(sg == 0) = 1; Li.th(r.plies) = sg*X(i,jj);
            end
        end
    end
if ~stiff                                         % stresses are linear in the loads: superpose unit-load solutions
    sM = zeros(N*nS,3); eM = sM;
    for k = find(any(LD ~= 0,1))
        e = zeros(6,1); e(k) = 1; Ru = cltAnalyze(M,L,e,0,H);
        sM = sM + kron(LD(:,k),Ru.sigMm); eM = eM + kron(LD(:,k),Ru.epsMm);
    end
    sH = repmat(R0.sigMh,N,1); eH = repmat(R0.epsMh,N,1); MeS = repmat({R0.Me},N,1); done = N;
else                                              % one lamination analysis per sample
    sM = zeros(N*nS,3); eM = sM; sH = sM; eH = sM; MeS = cell(N,1); done = N;
    for i = 1:N
        [Mi,Li] = sampleModel(i); Ri = cltAnalyze(Mi,Li,LD(i,:)',0,H); q = (i - 1)*nS + (1:nS);
        sM(q,:) = Ri.sigMm; eM(q,:) = Ri.epsMm; sH(q,:) = Ri.sigMh; eH(q,:) = Ri.epsMh; MeS{i} = Ri.Me;
        if ~isempty(prog) && mod(i,50) == 0 && prog(i/N/(1 + doUlt)), done = i; break; end
    end
end
MeS = MeS(1:done); X = X(1:done,:); LD = LD(1:done,:); N = done; sM = sM(1:N*nS,:); eM = eM(1:N*nS,:); sH = sH(1:N*nS,:); eH = eH(1:N*nS,:);
MeA = MeS{1}; fn = fieldnames(MeA)';
for f = fn                                        % one material row per sample and material
    v = MeA.(f{1}); if numel(v) ~= nm, continue; end
    if iscell(v) || ~stiff, MeA.(f{1}) = repmat(v(:),N,1); else, MeA.(f{1}) = reshape(cell2mat(cellfun(@(m) m.(f{1})(:),MeS,'UniformOutput',false)),[],1); end
end
for j = find(isStr)
    r = rv(j); q = (0:N-1)'*nm + r.mat; MeA.(r.prop)(q) = MeA.(r.prop)(q).*X(:,j)/M.(r.prop)(r.mat);
end
mrow = kron((0:N-1)'*nm,ones(nS,1)) + repmat(R0.mrow(:),N,1);
[~,SR] = failCalc(sM,sH,eM,eH,mrow,MeA,F,F.crit); lam = min(reshape(SR,nS,N),[],1)';
ult = [];
if doUlt
    ult = NaN(N,1);
    for i = 1:N
        [Mi,Li] = sampleModel(i); for j = find(isStr), Mi.(rv(j).prop)(rv(j).mat) = X(i,j); end
        try, P = progressiveFailure(Mi,Li,LD(i,:)',H,F,F.crit); ult(i) = P.ult; catch, end
        if ~isempty(prog) && mod(i,50) == 0 && prog(0.5 + 0.5*i/N), N = i; lam = lam(1:N); ult = ult(1:N); X = X(1:N,:); break; end
    end
end
ok = isfinite(lam); sL = sort(lam(ok)); nOk = numel(sL);
rB = basisRank(nOk,0.1,0.95); rA = basisRank(nOk,0.01,0.95); Bv = NaN; Av = NaN;
if rB > 0, Bv = sL(rB); end
if rA > 0, Av = sL(rA); end
drv = NaN(1,nr);
for j = 1:nr, if std(X(ok,j)) > 0, c = corrcoef(X(ok,j),lam(ok)); drv(j) = c(1,2); end, end
R = struct('lam',lam,'ult',ult,'X',X,'names',{names},'par',par,'pof',mean(lam <= 1),'mean',mean(sL),'cov',std(sL)/mean(sL), ...
    'B',Bv,'A',Av,'rB',rB,'rA',rA,'drivers',drv,'N',N);
end
