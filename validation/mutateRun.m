function R = mutateRun(srcFile,testScript)
% MUTATERUN  mutation testing of one source file against a fast test script (ub-mode lever; replaces 'mutator').
%   R = mutateRun(srcFile,testScript)  testScript: a script that sets allPass (true when every check passed). One mutant at a
%   time is written over srcFile: a relational operator flipped (< <=, > >=, == ~=), + and - swapped, && and || swapped, or one
%   statement line removed. A mutant is killed when the script errors or allPass is false. The original file is restored after
%   every mutant and on any error (onCleanup), so a crash leaves the source unchanged.
%   R: table line, mutation, killed; R.Properties.UserData = [killed total skipped] (lines of while loops get no mutant: one can loop
%   forever and a running test cannot be timed out; found in X28, where a removed step line hung the run for an hour). Refused when
%   the script fails on the unmutated source (X29: a script failing in a batch MATLAB killed every mutant in no time).
% Module: validation  |  used by: <user, ub-mode reviews>
src = fileread(srcFile); L = splitlines(src); orig = src;
cl = onCleanup(@() writeText(srcFile,orig));
if ~runScript(testScript)                                              % X29: a failing script kills every mutant and looks like a perfect score
    error('mutateRun:baseline','The test script does not pass on the unmutated %s: fix it first.',srcFile);
end
ops = {'<=','<';'>=','>';'<','<=';'>','>=';'==','~=';'~=','==';'&&','||';'||','&&';' + ',' - ';' - ',' + '};
mut = cell(0,3);                                                       % {line, description, new line}
inW = whileLines(L);                                                   % no mutants in while loops: one can loop forever, and a running test cannot be timed out (X28)
for i = 1:numel(L)
    code = regexprep(L{i},'%.*$',''); if isempty(strtrim(code)) || startsWith(strtrim(code),{'function','end','else','%'}) || inW(i), continue; end
    if ~any(startsWith(strtrim(code),{'if','for','while','elseif','switch','case','otherwise','try','catch'})) && endsWith(strtrim(code),';')
        mut(end+1,:) = {i,'line removed',''}; %#ok<AGROW>
    end
    for k = 1:size(ops,1)
        p = strfind(code,ops{k,1});
        for q = p
            if any(strcmp(ops{k,1},{'<','>'})) && q < numel(code) && code(q+1) == '=', continue; end   % part of <= or >=
            nl = [L{i}(1:q-1) ops{k,2} L{i}(q+numel(ops{k,1}):end)];
            mut(end+1,:) = {i,sprintf('%s -> %s at column %d',strtrim(ops{k,1}),strtrim(ops{k,2}),q),nl}; %#ok<AGROW>
        end
    end
end
killed = false(size(mut,1),1);
for m = 1:size(mut,1)
    Lm = L; Lm{mut{m,1}} = mut{m,3}; writeText(srcFile,strjoin(Lm,newline)); [~,fnm] = fileparts(srcFile); clear(fnm); rehash;
    try
        allPass = runScript(testScript); killed(m) = ~allPass;
    catch
        killed(m) = true;
    end
end
writeText(srcFile,orig); rehash;
R = table(cell2mat(mut(:,1)),mut(:,2),killed,'VariableNames',{'line','mutation','killed'});
R.Properties.UserData = [nnz(killed) numel(killed) nnz(inW)];          % killed, mutants, lines skipped (while loops)
end

function inW = whileLines(L)
% lines of while loops (header and body), found by counting block keywords as pkgtool does (strings, comments and bracket
% contents removed, so an "end" inside indexing does not count)
inW = false(numel(L),1); st = {};
for i = 1:numel(L)
    c = regexprep(regexprep(L{i},'''[^''\n]*''',''''''),'%.*$',''); prev = '';
    while ~strcmp(prev,c), prev = c; c = regexprep(c,'[\(\{\[][^\(\)\{\}\[\]]*[\)\}\]]','X'); end
    tk = regexp(c,'\<(if|for|parfor|while|switch|try|function|end)\>','match');
    inW(i) = any(strcmp([st tk],'while'));
    for t = tk
        if strcmp(t{1},'end'), st(end) = []; else, st{end+1} = t{1}; end %#ok<AGROW>
    end
end
end

function allPass = runScript(s)
allPass = false; evalc('run(s)');                                      % the script sets allPass in this workspace
end

function writeText(f,t)
fid = fopen(f,'w'); fprintf(fid,'%s',t); fclose(fid);
end
