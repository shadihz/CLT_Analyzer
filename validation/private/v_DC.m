function [rows,ev,rs] = v_DC(rows,full)
% DC. traceability of the results table (roadmap X69, docs/plans/X69.md): evidence type and restated-after-the-first-run flag of every
%   row from validation/traceability.csv, keyed by the row's first word (loop rows share an id). Orphan entries count only in a full
%   run (full = true). Tolerances fixed before the first run.
tr = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'traceability.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
kinds = {'closed form','published analytic','experiment','internal consistency','regression'};
id = @(r) cellfun(@strtok,r(:,1),'UniformOutput',false);
tf = ismember(id(rows),tr.id); orph = setdiff(tr.id,[id(rows); {'DC1';'DC2';'DC3';'DC4'}]);
if ~full, orph = {}; end
nBad = nnz(~tf) + numel(orph) + numel(tr.id) - numel(unique(tr.id));
rows(end+1,:) = rec('DC1 every result row has one entry in traceability.csv, ids unique, no orphan entry in a full run (missing + orphans + duplicates)',0,nBad,0, ...
    strjoin([id(rows(~tf,:))' strcat('orphan:',orph(:))'],' '));
okV = ismember(tr.evidence,kinds) & ismember(tr.restated,[0 1]);
rows(end+1,:) = rec('DC2 evidence takes only the five types, restated only 0 / 1 (bad entries)',0,nnz(~okV),0,strjoin(tr.id(~okV)',' '));
sp = {'BZ4','published analytic'; 'AK26','experiment'; 'CS4','internal consistency'; 'BV0','published analytic'; 'C6','closed form'; 'V5','regression'};
[~,j] = ismember(sp(:,1),tr.id); [~,k] = ismember({'BZ3';'BW2';'BY5'},tr.id);
okS = all(j > 0) && all(k > 0) && isequal(tr.evidence(j),sp(:,2)) && all(tr.restated(k) == 1);
rows(end+1,:) = rec('DC3 spot checks: BZ4, BV0 published analytic, AK26 experiment, CS4 internal consistency, C6 closed form, V5 regression; BZ3, BW2, BY5 restated (1 if one differs)',0,~okS,0,'');
[~,ix] = ismember(id(rows(1:end-3,:)),tr.id);
c = histcounts(categorical(tr.evidence(ix(ix > 0)),kinds));
rows(end+1,:) = rec('DC4 the per-type counts add up to the row count (difference)',0,size(rows,1) - 3 - sum(c),0,strjoin(strcat(kinds,{': '},string(c)),', '));
[~,ix] = ismember(id(rows),tr.id); ev = repmat({''},size(rows,1),1); rs = NaN(size(rows,1),1);
ev(ix > 0) = tr.evidence(ix(ix > 0)); rs(ix > 0) = tr.restated(ix(ix > 0));
end
