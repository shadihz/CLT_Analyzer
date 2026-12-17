function [g,f,n] = gaLocal(fit,g,f,A)
% Module: study (private)  |  used by: gaRun
% local search after a genetic run (roadmap X34): every change of one gene, of two genes (all value pairs) and every swap of two
% genes of g; the best taken while it improves (steepest ascent); n = fitness evaluations
n = 0; G = numel(g);
while true
    C = gaNeighbours(g,A); v = fit(C); n = n + numel(v); [m,i] = max(v);
    if m <= f + 1e-12*abs(f), return; end
    g = C(i,:); f = m;
end
end
