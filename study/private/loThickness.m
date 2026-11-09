function treq = loThickness(lamB,lamF,th,ev)
% Module: study (private)  |  used by: loDetails
% ply thickness for factor 1: buckling D ~ t^3; failure in-plane stresses ~ 1/t (exact without residual stresses, else bisection)
t = ev.t; sb = 0; sf2 = 0;
if ~strcmp(ev.opt.objective,'failure') && isfinite(lamB), sb = lamB^(-1/3); end
if ~strcmp(ev.opt.objective,'buckling') && isfinite(lamF)
    if ~ev.H.on, sf2 = 1/lamF;
    else
        lo = log(1e-3); hi = log(1e3);
        for it = 1:50, md = (lo + hi)/2; if loFpf(ev,th,t*exp(md)) >= 1, hi = md; else, lo = md; end, end
        sf2 = exp(hi);
    end
end
treq = t*max(sb,sf2);
end
