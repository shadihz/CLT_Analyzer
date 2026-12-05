function r = studyPooled(m,~,~,~)
% STUDYPOOLED  basis values from structured test data, one line per specimen 'environment batch value' (CMH-17 pooling across
% environments, basisPooled; old GUI stPooled): per environment n, mean, batch check, B / A basis and the method used.
% Module: gui (private)  |  used by: modelStudy
s = m.study;
c = regexp(strtrim(cellstr(s.data)),'^(\S+)[\s,;]+(\S+)[\s,;]+(\S+)$','tokens','once'); c = c(~cellfun(@isempty,c));
if isempty(c), error('Structured data: one line per specimen, "environment batch value".'); end
c = vertcat(c{:}); x = str2double(c(:,3)); [~,~,b] = unique(c(:,2),'stable');
if any(isnan(x)), error('Structured data: the third entry of every line must be a number.'); end
Rp = basisPooled(c(:,1),b,x,struct('method','cv')); nE = numel(Rp.envs); [~,iE] = ismember(c(:,1),Rp.envs);
f4 = @(v) sprintf('%.4g',v); d = cell(nE,6);
for e = 1:nE
    E = Rp.E(e); [ip,jp] = ismember(Rp.envs{e},Rp.pooled.envs); B = E.single.B; A = E.single.A;
    if ip, B = Rp.pooled.B(jp); A = Rp.pooled.A(jp); elseif ~isempty(E.anova), B = E.anova.B; A = E.anova.A; end
    d(e,:) = {Rp.envs{e},sprintf('%d',E.n),f4(E.mean),sprintf('ADK %.3f (critical %.3f)',E.adk.stat,E.adk.crit(2)),[f4(B) ' / ' f4(A)],E.decision};
end
msg = sprintf('Study: basis values from structured data, %d environments, %d pooled across environments.',nE,numel(Rp.pooled.envs));
r = struct('T',cell2table(d,'VariableNames',{'environment','n','mean','batches','basis','method'}),'data',{d},'colN',{{'environment','n','mean','batches','B / A basis','method'}}, ...
    'msg',msg,'plot',struct('iE',iE,'b',b,'x',x,'envs',{Rp.envs},'nPool',numel(Rp.pooled.envs),'cv',Rp.pooled.cv));
end
