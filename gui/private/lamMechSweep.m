function [xs,idx] = lamMechSweep(r,v)
% LAMMECHSWEEP  mechanism indices (applied load + environment) over a temperature (v = 2) or moisture sweep (v = 3);
% r = the model's results (R, L, M, H, F).
% Module: gui (private)  |  used by: lamHyg3
H = r.H; M = r.M; L = r.L;
if v == 2
    used = unique(L.mat); okm = used(M.Tg0(used) > H.Tref);
    xs = linspace(-50,ternary(isempty(okm),150,min(M.Tg0(okm)) - 10),14);
else
    xs = linspace(0,3,13);
end
idx = zeros(numel(xs),7);
for j = 1:numel(xs)
    Hx = H; Hx.on = true; if v == 3 && isfield(Hx,'Mprof'), Hx = rmfield(Hx,'Mprof'); end   % the moisture sweep sets M itself
    if v == 2, Hx.T = xs(j); else, Hx.Mc = xs(j); end
    R1 = cltAnalyze(M,L,r.R.loads,0,Hx);
    [~,~,~,fim] = failMech(R1.sigMm,R1.sigMh,R1.epsMm,R1.epsMh,R1.mrow,R1.Me,r.F);
    idx(j,:) = max(fim,[],1);
end
end
