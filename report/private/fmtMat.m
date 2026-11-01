function s = fmtMat(X,fmt)
% Module: report (private)  |  used by: buildReport
s = '';
for r = 1:size(X,1)
    s = [s '   ' sprintf(fmt,X(r,:)) newline]; %#ok<AGROW>
end
s = s(1:end-1);
end
