function R = basisPooled(env,batch,x,opt)
% BASISPOOLED  basis values from structured data (batches within environments), CMH-17-1H Vol. 1 Figure 8.3.1.1(a) (roadmap X26).
%   R = basisPooled(env,batch,x,opt)  env: environment of each value (cellstr / string), batch: batch of each value, x: the values.
%   Per environment: maximum normed residual within each batch and over the environment (flagged, not removed), the k-sample
%   Anderson-Darling test of the batches (alpha 0.025), the single-point values (basisValues) and, when the batches differ, the ANOVA
%   values (basisAnova). The environments whose batches agree are pooled after normalising by their means; Levene's test (about the
%   median) on the normalised data removes, one at a time, the environment whose CV is farthest from the median CV until the rest pass.
%   Pooled values (CMH-17 8.3.5.5, factors 8.3.5.5.1.1): pooled CV (Bcv, Acv), pooled standard deviation (Bsd, Asd), modified CV
%   (8.4.4; Bmod, Amod from the pooled standard deviation of the modified data). opt.method 'cv' (default, as NCAMP) | 'sd' sets B, A.
%   R: envs, E (per environment: n, mean, sd, cv, batches [mean sd n MNR critical] per batch, batchOutlier, outliers, adk (stat, crit at
%   0.01 / 0.025 / 0.05, pass), single, anova, decision), levene (first, final: envs, F, Fmod, Fcrit), pooled (envs, cv, B, A, Bcv,
%   Acv, Bsd, Asd, modcv, Bmod, Amod).
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): poolEnv (mnrOutliers, adkTest), poolSelect (poolNorm, leveneF), poolBasis (pooledK, modCV), poolDecision.
if nargin < 4, opt = struct(); end
env = cellstr(env(:)); batch = batch(:); x = x(:);
if numel(env) ~= numel(x) || numel(batch) ~= numel(x) || any(~isfinite(x)), error('basisPooled:data','Each value needs an environment and a batch, and finite values.'); end
envs = unique(env,'stable')'; E = [];
for j = 1:numel(envs), q = strcmp(env,envs{j}); E = [E poolEnv(x(q),batch(q))]; end %#ok<AGROW>
pass = [E.adk]; [sel,lev] = poolSelect(E,find([pass.pass]));
P = poolBasis(E(sel)); P.envs = envs(sel);
if isfield(opt,'method') && strcmp(opt.method,'sd'), P.B = P.Bsd; P.A = P.Asd; else, P.B = P.Bcv; P.A = P.Acv; end
for j = 1:numel(E), E(j).decision = poolDecision(E(j),ismember(j,sel)); end
R = struct('envs',{envs},'E',E,'levene',lev,'pooled',P);
end
