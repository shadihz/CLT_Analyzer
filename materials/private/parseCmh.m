function R = parseCmh(L,sel,mSel)
% Module: materials (private)  |  used by: importMaterialPDF
% CMH-17 Volume 2 data tables: one block per 'MATERIAL:' line
R = pdfRecord(); mi = [find(startsWith(strtrim(L),'MATERIAL:')); numel(L) + 1];
for b = 1:numel(mi) - 1, R = [R cmhBlock(L(mi(b):mi(b+1)-1),sel,mSel)]; end %#ok<AGROW>
end
