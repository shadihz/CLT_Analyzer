function exportReportDoc(file,lines,fp,ax)
% Module: report (public)  |  used by: <GUI>
% writes the report by file type (roadmap F1): .txt the report lines only (as before); .docx / .pdf (MATLAB Report Generator) a title,
% the model fingerprint fp (cellstr, e.g. modelSummary), the report with its '---' / '===' lines as headings and the rest in a
% fixed-width font (the tables stay aligned), and one picture per axes in ax with the axes title as caption.
[~,~,ext] = fileparts(file); ext = lower(erase(ext,'.')); lines = cellstr(lines);
switch ext
    case 'txt'
        fid = fopen(file,'w'); if fid < 0, error('exportReportDoc:write','Cannot write %s',file); end
        fprintf(fid,'%s\n',lines{:}); fclose(fid); return
    case {'docx','pdf'}
    otherwise, error('exportReportDoc:format','Unknown report type ''%s'': use .docx, .pdf or .txt.',ext);
end
import mlreportgen.dom.*
tmp = tempname; mkdir(tmp); cleanTmp = onCleanup(@() rmdir(tmp,'s'));      % pictures must exist until the document is closed
d = Document(file,ext);
pre = {FontFamily('Consolas'),FontSize('7.5pt'),WhiteSpace('preserve'),OuterMargin('0pt','0pt','0pt','0pt')};
append(d,Heading1('CLT Laminate Analyzer report')); append(d,Heading2('Model fingerprint'));
for k = 1:numel(fp), p = Paragraph(fp{k}); p.Style = pre; append(d,p); end
for k = 1:numel(lines)
    s = lines{k};
    if startsWith(strtrim(s),{'---','==='})
        t = regexprep(s,'^[\s=-]+|[\s=-]+$',''); if ~isempty(t), append(d,Heading2(t)); end
    else
        if isempty(s), s = ' '; end
        p = Paragraph(s); p.Style = pre; append(d,p);
    end
end
if ~isempty(ax), append(d,Heading2('Figures')); end
for k = 1:numel(ax)
    f = fullfile(tmp,sprintf('f%d.png',k));
    try, exportgraphics(ax(k),f,'Resolution',150); catch, continue; end   % a plot that cannot be drawn is left out, the report still goes out
    in = imfinfo(f); sc = min(16/in.Width,11/in.Height); im = Image(f);      % at most 16 cm wide, 11 cm high: picture and caption share a page
    im.Width = sprintf('%.2fcm',sc*in.Width); im.Height = sprintf('%.2fcm',sc*in.Height); append(d,im);
    t = strjoin(string(ax(k).Title.String),' '); if strlength(t) > 0, append(d,Paragraph(char("Figure " + k + ": " + t))); end
end
close(d);
end
