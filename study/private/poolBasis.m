function P = poolBasis(E)
% Module: study (private)  |  used by: basisPooled
% pooled basis values of the environments E (CMH-17 8.3.5.5): pooled CV (normalised data), pooled standard deviation (original data),
% and the pooled standard deviation of the modified-CV data; NaN when fewer than two environments are pooled
P = struct('cv',NaN,'Bcv',[],'Acv',[],'Bsd',[],'Asd',[],'modcv',NaN,'Bmod',[],'Amod',[],'kB',[],'kA',[]);
if numel(E) < 2, return; end
nj = [E.n]; f = sum(nj) - numel(E); m = [E.mean]; cs = modCV([E.cv])/100;
cvp = sqrt(sum((nj - 1).*([E.cv]/100).^2)/f); sdp = sqrt(sum((nj - 1).*[E.sd].^2)/f); sdm = sqrt(sum((nj - 1).*(cs.*m).^2)/f);
[kB,kA] = pooledK(nj,f);
P = struct('cv',100*cvp,'Bcv',m.*(1 - kB*cvp),'Acv',m.*(1 - kA*cvp),'Bsd',m - kB*sdp,'Asd',m - kA*sdp, ...
    'modcv',100*sqrt(sum((nj - 1).*cs.^2)/f),'Bmod',m - kB*sdm,'Amod',m - kA*sdm,'kB',kB,'kA',kA);
end
