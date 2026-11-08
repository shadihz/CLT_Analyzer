function [L,spl,num] = csvLines(file)
% Module: materials (private)  |  used by: importMaterialCSV
% non-empty lines of a CSV file, a field splitter for its delimiter (',' ';' or tab, quoted fields) and a number parser
% (';' files may use decimal commas)
txt = fileread(file); L = regexp(txt,'\r?\n','split'); L = L(~cellfun(@(s) isempty(strtrim(s)),L));
if numel(L) < 2, error('importMaterialCSV:format','The file %s has no data rows.',file); end
cnt = [nnz(L{1} == ',') nnz(L{1} == ';') nnz(L{1} == sprintf('\t'))]; dls = {',',';',sprintf('\t')}; [~,id] = max(cnt); dl = dls{id};
dre = regexprep(dl,'\t','\\t');
spl = @(s) cellfun(@(c) strtrim(strrep(regexprep(c,'^"(.*)"$','$1'),'""','"')),regexp(s,['("(?:[^"]|"")*"|[^' dre ']*)'],'match','emptymatch'),'UniformOutput',false);
if dl == ';', num = @(s) str2double(strrep(s,',','.')); else, num = @(s) str2double(s); end
end
