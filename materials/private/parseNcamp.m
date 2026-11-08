function R = parseNcamp(L,txt,isEnv,sel,mSel)
% Module: materials (private)  |  used by: importMaterialPDF
% NCAMP statistical analysis report (NCP-RP-...): one statistics table per property (lines isEnv start them) plus nu12 from the summary
R = pdfRecord();
t = regexp(txt,'Report No:\s*([^\r\n]*?)\s*\r?\n','tokens','once'); rid = 'NCAMP report'; if ~isempty(t), rid = t{1}; end
t = regexp(txt,'Prepreg Material:\s*([^\r\n]*?)(\s{2,}|\r?\n)','tokens','once'); mat = 'NCAMP material'; if ~isempty(t), mat = strtrim(t{1}); end
if ~isempty(mSel) && ~contains(lower(mat),mSel), return; end
for e = find(isEnv)', R = [R ncampTable(L,e,isEnv,mat,rid,sel)]; end %#ok<AGROW>
R = [R ncampNu12(L,mat,rid)];
end
