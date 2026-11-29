function msg = matImportMsg(f,n,inf_,nbB)
% MATIMPORTMSG  status text of an import: count, document tables, B-basis strengths, estimated and missing values, warnings
% (old GUI importStatus).
% Module: gui (private)  |  used by: matImport
msg = sprintf('Imported %d material(s) from %s',n,f);
if ~strcmp(inf_.format,'CSV'), msg = sprintf('%s (%s tables; %d incomplete environment(s) left out)',msg,inf_.format,numel(inf_.skipped)); end
if nbB > 0, msg = sprintf('%s; %d strengths set to B-basis',msg,nbB); end
lists = {'estimated','estimated: %s';'notGiven','not given (0): %s';'warnings','WARNINGS: %s'};
for j = 1:3, if ~isempty(inf_.(lists{j,1})), msg = sprintf(['%s; ' lists{j,2}],msg,strjoin(inf_.(lists{j,1}),', ')); end, end
end
