function R = mutateRun(srcFile,testScript)
% MUTATERUN  mutation testing of one source file against a fast test script (ub-mode lever; replaces 'mutator').
%   R = mutateRun(srcFile,testScript)  testScript: a script that sets allPass (true when every check passed). One mutant at a
%   time is written over srcFile: a relational operator flipped (< <=, > >=, == ~=), + and - swapped, && and || swapped, or one
%   statement line removed. A mutant is killed when the script errors or allPass is false. The original file is restored after
%   every mutant and on any error (onCleanup), so a crash leaves the source unchanged.
%   R: table line, mutation, killed; R.Properties.UserData = [killed total].
% Module: validation  |  used by: <user, ub-mode reviews>
src = fileread(srcFile); L = splitlines(src); orig = src;
cl = onCleanup(@() writeText(srcFile,orig));
ops = {'<=','<';'>=','>';'<','<=';'>','>=';'==','~=';'~=','==';'&&','||';'||','&&';' + ',' - ';' - ',' + '};
mut = {};                                                              % {line, description, new line}
for i = 1:numel(L)
    code = regexprep(L{i},'%.*$',''); if isempty(strtrim(code)) || startsWith(strtrim(code),{'function','end','else','%'}), continue; end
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
R.Properties.UserData = [nnz(killed) numel(killed)];
end

function allPass = runScript(s)
allPass = false; evalc('run(s)');                                      % the script sets allPass in this workspace
end

function writeText(f,t)
fid = fopen(f,'w'); fprintf(fid,'%s',t); fclose(fid);
end
