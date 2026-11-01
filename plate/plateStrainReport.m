function lines = plateStrainReport(Rec,R,L)
% PLATESTRAINREPORT  largest ply strains of a plate result against the material strain limits (text lines for the report).
%   lines = plateStrainReport(Rec,R,L)   Rec = plateRecover output, R = cltAnalyze output, L = laminate
% The strain, not the deflection, decides failure: a deflection of several thicknesses can go with strains far below the limits,
% and a small deflection can already crack the matrix. The strain limits are Xt/E1, Xc/E1 (fibre), Yt/E2, Yc/E2 (transverse)
% and S/G12 (shear) of the environment-adjusted materials. Per category the worst point (largest strain / limit) is reported.
% Module: plate (public)  |  used by: <GUI>
n = numel(L.t); Me = R.Me; cat = {'fibre direction (eps1)','transverse (eps2)','shear (gamma12)'};
best = repmat(struct('ratio',-1,'val',0,'lim',1,'x',0,'y',0,'ply',0,'surf',1),1,3);
for k = 1:n
    m = L.mat(k); E1 = Me.E1(m)*1e3; E2 = Me.E2(m)*1e3; G12 = Me.G12(m)*1e3;
    lim = {[Me.Xt(m)/E1 Me.Xc(m)/E1],[Me.Yt(m)/E2 Me.Yc(m)/E2],[Me.S(m)/G12 Me.S(m)/G12]};
    for j = 1:2
        r = 2*(k-1) + j; ev = {Rec.ep1(:,r),Rec.ep2(:,r),Rec.gp12(:,r)};
        for c = 1:3
            e = ev{c}; lt = lim{c}(1); lc = lim{c}(2);
            ratio = max(e/lt,-e/lc); if c == 3, ratio = abs(e)/lt; end
            [rm,i] = max(ratio);
            if ~isempty(rm) && ~isnan(rm) && rm > best(c).ratio
                if e(i) >= 0 || c == 3, lm = lt; else, lm = lc; end
                best(c) = struct('ratio',rm,'val',e(i),'lim',lm,'x',Rec.xc(i),'y',Rec.yc(i),'ply',k,'surf',j);
            end
        end
    end
end
sname = {'bottom','top'};
lines = {'  largest ply strains against the material strain limits (the strain, not the deflection, decides failure):'};
for c = 1:3
    b = best(c);
    lines{end+1} = sprintf('    %-23s %+.3f %%  against the limit %.3f %%  (%.0f %% of it)  at (x=%.1f, y=%.1f), ply %d, %s surface', ...
        cat{c},100*b.val,100*b.lim,100*b.ratio,b.x,b.y,b.ply,sname{b.surf}); %#ok<AGROW>
end
end
