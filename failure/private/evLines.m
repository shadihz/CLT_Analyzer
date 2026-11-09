function ev = evLines(it)
% Module: failure (private)  |  used by: resultEvidence
% evidence result from the rows it (level, text): level, text, nBad (NOT VALIDATED items) and the report block lines
ev.level = it(:,1); ev.text = it(:,2); ev.nBad = nnz(strcmp(ev.level,'NOT VALIDATED'));
ev.lines = {'HOW FAR TO TRUST THESE RESULTS  (TESTED = compared with published tests; CHECKED = theory only; NOT VALIDATED = no data behind it, do not rely on it)'};
for k = 1:size(it,1), ev.lines{end+1} = sprintf('  %-14s %s',it{k,1},it{k,2}); end
end
