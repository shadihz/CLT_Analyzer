function txt = pdfLayoutText(file)
% Module: materials (private)  |  used by: importMaterialPDF
% text of a PDF with its page layout kept (pdftotext -layout: poppler on the path, or Calibre's copy); other files are read as text
[~,~,ext] = fileparts(file);
if ~strcmpi(ext,'.pdf'), txt = fileread(file,'Encoding','UTF-8'); return; end
if ~isfile(file), error('importMaterialPDF:file','File not found: %s',file); end
% poppler copies first: Xpdf's pdftotext (e.g. the one shipped with Git for Windows) places table columns differently
exe = {'C:\Program Files\Calibre2\app\bin\pdftotext.exe','/usr/bin/pdftotext','/usr/local/bin/pdftotext','/opt/homebrew/bin/pdftotext','pdftotext'};
out = [tempname '.txt']; fclose(fopen(out,'w')); cl = onCleanup(@() delete(out));   % exists, so the clean-up never warns
for k = 1:numel(exe)
    if k < numel(exe) && ~isfile(exe{k}), continue; end
    [st,~] = system(sprintf('"%s" -layout -enc UTF-8 "%s" "%s"',exe{k},file,out));
    if st == 0 && isfile(out), txt = fileread(out,'Encoding','UTF-8'); return; end
end
error('importMaterialPDF:pdftotext',['No pdftotext found (poppler or Calibre). Convert the PDF with "pdftotext -layout file.pdf file.txt" ' ...
    'and import the .txt file.']);
end
