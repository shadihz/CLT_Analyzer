function guiLog_(tag,c)
% appends a block of text to the file named by CLT_GUILOG (temporary behaviour log for refactoring)
f = getenv('CLT_GUILOG'); if isempty(f), return; end
if ~iscell(c), c = {evalc('disp(c)')}; end
fid = fopen(f,'a'); fprintf(fid,'=== %s\n%s\n',tag,strjoin(cellfun(@char,c(:)','UniformOutput',false),newline)); fclose(fid);
end
