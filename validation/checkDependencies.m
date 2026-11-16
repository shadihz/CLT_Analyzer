function ok = checkDependencies(root)
% CHECKDEPENDENCIES  verify the module layering rules (docs/README.md) after any edit.
%   A module may call only the modules listed below; private functions are visible only inside their module.
if nargin < 1, root = fileparts(fileparts(mfilename('fullpath'))); end
allowed = struct('core',{{}},'materials',{{}},'utils',{{}},'gui_helpers',{{}}, ...
    'failure',{{'core'}},'plate',{{'failure'}},'report',{{'failure','utils'}},'modelio',{{'utils'}},'study',{{'core','failure','plate'}}, ...
    'validation',{{'core','materials','failure','plate','report','utils','modelio','study','gui'}}, ...
    'gui',{{'core','failure','gui_helpers','materials','plate','report','utils','modelio','study'}});
files = dir(fullfile(root,'**','*.m')); n = numel(files);
mod = cell(n,1); priv = false(n,1); fn = cell(n,1); txt = cell(n,1);
for k = 1:n
    rel = strrep(files(k).folder,root,''); parts = strsplit(rel,filesep); parts = parts(~cellfun(@isempty,parts));
    if isempty(parts), mod{k} = 'gui'; else, mod{k} = parts{1}; end
    priv(k) = any(strcmp(parts,'private')); fn{k} = files(k).name(1:end-2);
    t = fileread(fullfile(files(k).folder,files(k).name));
    t = regexprep(t,'''[^''\n]*''',''''''); txt{k} = regexprep(t,'%[^\n]*','');
end
bad = 0;
for k = 1:n
    for j = 1:n
        if j == k || strcmp(mod{j},mod{k}) && ~priv(j), continue; end
        if isempty(regexp(txt{k},['\<' fn{j} '\s*\(|@' fn{j} '\>'],'once')), continue; end
        if priv(j) && ~strcmp(mod{j},mod{k})
            fprintf('VIOLATION: %s/%s uses the PRIVATE function %s of module %s\n',mod{k},fn{k},fn{j},mod{j}); bad = bad + 1;
        elseif ~strcmp(mod{j},mod{k}) && ~ismember(mod{j},allowed.(mod{k}))
            fprintf('VIOLATION: module %s (%s) calls module %s (%s) - not allowed\n',mod{k},fn{k},mod{j},fn{j}); bad = bad + 1;
        end
    end
end
ok = bad == 0;
if ok, fprintf('Dependency check passed: %d files, no violations.\n',n); else, fprintf('%d violation(s).\n',bad); end
end
