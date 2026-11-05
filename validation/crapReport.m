function T = crapReport(infoFile,outCsv)
% CRAPREPORT  CRAP score of every function: complexity^2 * (1 - coverage)^3 + complexity (ub-mode lever; replaces 'crapper').
%   T = crapReport(infoFile,outCsv)  infoFile: a .mat with the profiler info of a test run; when it does not exist, runAll runs
%   under the profiler first and its info is saved there (about an hour). outCsv (optional): the table written as CSV.
%   Complexity: McCabe from checkcode -cyc (anonymous functions count in their parent). Coverage: statement lines of the function's
%   own body (nested functions excluded, from mtree) that the profiler saw executed. T: file, name, line, complexity, statements,
%   covered, coverage, crap; sorted by crap, highest first.
% Module: validation  |  used by: <user, ub-mode reviews>
root = fileparts(fileparts(mfilename('fullpath')));
if ~isfile(infoFile)
    profile clear; profile on; runAll(true); p = profile('info'); profile off; save(infoFile,'p');
else
    p = load(infoFile).p;
end
ex = containers.Map('KeyType','char','ValueType','any');            % file -> executed lines
for k = 1:numel(p.FunctionTable)
    f = p.FunctionTable(k).FileName; if isempty(f) || ~startsWith(f,root), continue; end
    l = p.FunctionTable(k).ExecutedLines; if isempty(l), continue; end
    if isKey(ex,f), ex(f) = union(ex(f),l(:,1)); else, ex(f) = unique(l(:,1)); end
end
fl = dir(fullfile(root,'**','*.m')); fl = fl(~contains({fl.folder},{'devtools','golden'}));
rows = {};
for k = 1:numel(fl)
    f = fullfile(fl(k).folder,fl(k).name); if isKey(ex,f), e = ex(f); else, e = []; end
    rows = [rows; fileRows(f,e,root)]; %#ok<AGROW>
end
T = cell2table(rows,'VariableNames',{'file','name','line','complexity','statements','covered','coverage','crap'});
T = sortrows(T,'crap','descend');
if nargin > 1 && ~isempty(outCsv), writetable(T,outCsv); end
end

function rows = fileRows(f,e,root)
% one row per function of file f; e = executed line numbers
rows = {};
t = mtree(f,'-file'); if count(t) == 0, return; end
fn = mtfind(t,'Kind','FUNCTION'); id = indices(fn); nF = numel(id); if nF == 0, return; end
first = zeros(nF,1); last = first; nm = cell(nF,1);
for j = 1:nF, n = select(t,id(j)); first(j) = lineno(n); last(j) = max(lineno(n.Tree)); nm{j} = char(string(Fname(n))); end
st = mtfind(t,'Kind',{'EXPR','PRINT','IF','FOR','PARFOR','WHILE','SWITCH','TRY','RETURN','BREAK','CONTINUE','GLOBAL','PERSISTENT'});
sl = unique(lineno(st));
m = checkcode(f,'-cyc','-id'); m = m(contains({m.message},'McCabe') & ~contains({m.message},'anonymous'));
cc = containers.Map('KeyType','double','ValueType','double'); for j = 1:numel(m), cc(m(j).line) = str2double(regexp(m(j).message,'is (\d+)\.','tokens','once')); end
rel = erase(f,[root filesep]);
for j = 1:nF
    own = sl(sl >= first(j) & sl <= last(j));
    inner = find(first > first(j) & last <= last(j));                  % nested functions: their lines are theirs
    for q = inner', own = own(own < first(q) | own > last(q)); end
    c = NaN; if isKey(cc,first(j)), c = cc(first(j)); end
    nS = numel(own); nC = numel(intersect(own,e)); cov = 1; if nS > 0, cov = nC/nS; end
    rows(end+1,:) = {rel,nm{j},first(j),c,nS,nC,cov,c^2*(1 - cov)^3 + c}; %#ok<AGROW>
end
end
