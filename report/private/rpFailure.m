function o = rpFailure(R)
% Module: report (private)  |  used by: buildReport
% report block: first-ply failure per criterion (max FI, min SR, critical ply and surface, mode) with the reading notes
Fa = R.fail;
o = {'--- FAILURE ANALYSIS (first-ply failure, plane stress) ------------', ' Criterion          max FI    min SR   critical ply/surface   mode'};
for c = 1:6
    [mx,rw] = max(Fa.FI(:,c)); [mn,rs] = min(Fa.SR(:,c));
    if isinf(mn), rr = rw; else, rr = rs; end
    o{end+1} = sprintf(' %-16s %8.3f %9.3f   L%-2d (%-6s)  %s   [%s]', ...
        Fa.names{c},mx,mn,R.layer(rr),R.surf{rr},Fa.mode{rr,c},ternary(mx>=1,'FAILED','safe')); %#ok<AGROW>
end
o = [o {' FI >= 1: ply failed.  SR = factor on the applied MECHANICAL load at first-ply', ...
    ' failure (hygrothermal load kept constant): SR < 1 failed, SR = 0 failed by the', ...
    ' environment alone, SR = Inf no mechanical load applied.  Max-stress/strain FI are', ...
    ' linear ratios, Tsai-Hill/Tsai-Wu FI are quadratic -> compare criteria via SR.', ...
    ' Mechanism-based = scenarios of the tab "Loads & environment" (linearised indices, FI = 1/SR).', ''}];
end
