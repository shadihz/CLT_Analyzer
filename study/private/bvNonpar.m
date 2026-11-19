function np = bvNonpar(xs,T)
% Module: study (private)  |  used by: basisValues
% nonparametric basis values of the sorted sample xs (CMH-17 8.3.4.5): rank method for n >= 29 (B) / 299 (A), Hanson-Koopmans below
% (T = basisTables; between tabulated n the next lower one: larger k, conservative). Ties at the bottom (roadmap X74): no Hanson-Koopmans
% value, and np.note says why ('' when both values exist): x(r) = x(1) for B as CMH-17-1H 8.3.6.6.4.2, x(n) = x(1) for A (no scatter)
n = numel(xs); np = struct('method','','rB',NaN,'kB',NaN,'kA',NaN,'B',NaN,'A',NaN,'note','');
nt = {}; why = {'Hanson-Koopmans B-basis not computed: the value of rank %d equals the smallest, x(r) = x(1) (CMH-17-1H 8.3.6.6.4.2: the equation must not be used then)', ...
    'Hanson-Koopmans A-basis not computed: all values are equal, x(n) = x(1) (no scatter in the sample; the equation would return x(1), which is not conservative)'};
if n >= 29, np.method = 'rank'; np.rB = basisRank(n,0.10,0.95); np.B = xs(np.rB);
else
    np.method = 'Hanson-Koopmans'; r = T.hkB(n - 1,2); np.rB = r; np.kB = T.hkB(n - 1,3);
    if xs(r) > xs(1), np.B = xs(r)*(xs(1)/xs(r))^np.kB; else, nt{end+1} = sprintf(why{1},r); end
end
if n >= 299, np.A = xs(basisRank(n,0.01,0.95));
else
    np.kA = T.hkA(find(T.hkA(:,1) <= n,1,'last'),2);
    if xs(n) > xs(1), np.A = xs(n)*(xs(1)/xs(n))^np.kA; else, nt{end+1} = why{2}; end
end
np.note = strjoin(nt,'; ');
end
