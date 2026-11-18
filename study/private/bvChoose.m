function R = bvChoose(R)
% Module: study (private)  |  used by: basisValues
% model choice of CMH-17 8.3.6.5.4: normal if its OSL > 0.05, else the better of Weibull and lognormal above 0.05, else
% nonparametric; R.chosen, R.B, R.A
if R.normal.osl > 0.05, R.chosen = 'normal';
else
    o = [R.weibull.osl R.lognormal.osl]; o(isnan(o)) = 0; [om,io] = max(o);
    if om > 0.05, nm = {'weibull','lognormal'}; R.chosen = nm{io}; else, R.chosen = 'nonparametric'; end
end
if strcmp(R.chosen,'nonparametric'), R.B = R.nonpar.B; R.A = R.nonpar.A; else, R.B = R.(R.chosen).B; R.A = R.(R.chosen).A; end
end
