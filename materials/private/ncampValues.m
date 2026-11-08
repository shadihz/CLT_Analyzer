function V = ncampValues(L,e,last,c)
% Module: materials (private)  |  used by: ncampTable
% Mean, Stdev, No. Spec. and B-basis (or B-estimate, not the modified-CV block) of the columns centred at c, lines e+1 .. last
n = numel(c); V = struct('mean',NaN(1,n),'sd',NaN(1,n),'n',NaN(1,n),'B',NaN(1,n)); inMod = false;
for k = e+1:last
    s = L{k}; inMod = inMod || contains(s,'Mod CV Basis');
    fd = ncampRowField(s,inMod); if isempty(fd), continue; end
    [v,cv] = numbersAt(s);
    for i = 1:numel(v), [dm,j] = min(abs(c - cv(i))); if dm < 10 && isnan(V.(fd)(j)), V.(fd)(j) = v(i); end, end
end
end
