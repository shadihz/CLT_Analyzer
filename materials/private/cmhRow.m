function V = cmhRow(V,s,lb,le,ec,sc,sk,sel)
% Module: materials (private)  |  used by: cmhBlock
% values of one labelled row into V (first value per column wins; V = [] starts a property); with sub-columns only the selected
% kind, except No. Specimens
if isempty(V), n = numel(ec); V = struct('mean',NaN(1,n),'cv',NaN(1,n),'n',NaN(1,n),'B',NaN(1,n)); end
[v,cv] = numbersAt(s(le+1:end)); cv = cv + le;
fds = {'mean','cv','B','n'}; fd = fds{strcmp({'Mean','CV(%)','B-value','No. Specimens'},lb)};
for i = 1:numel(v)
    if ~isempty(sc)
        [~,jj] = min(abs(sc - cv(i))); [~,j] = min(abs(ec - sc(jj))); keep = strcmp(lb,'No. Specimens') || strcmp(sk{jj},sel);
    else
        [~,j] = min(abs(ec - cv(i))); keep = true;
    end
    if keep && isnan(V.(fd)(j)), V.(fd)(j) = v(i); end
end
end
