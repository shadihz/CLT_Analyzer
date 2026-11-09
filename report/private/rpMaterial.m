function o = rpMaterial(R,M,H,i)
% Module: report (private)  |  used by: buildReport
% report lines of material i: source (imported, roadmap F4), elastic constants, nominal Q, strengths, expansion, core data,
% environment-adjusted values
E1 = M.E1(i); E2 = M.E2(i); G = M.G12(i); n12 = M.nu12(i); n21 = n12*E2/E1; den = 1-n12*n21;
o = {sprintf('m%d = %s',i,M.name{i})};
if isfield(M,'source') && numel(M.source) >= i && ~isempty(M.source{i}), o{end+1} = ['   source: ' M.source{i}]; end
o{end+1} = sprintf('   E1=%.3f  E2=%.3f  G12=%.3f GPa   nu12=%.4f  nu21=%.4f',E1,E2,G,n12,n21);
o{end+1} = sprintf('   Q11=%.3f  Q22=%.3f  Q12=%.3f  Q66=%.3f GPa  (nominal)',E1/den,E2/den,n12*E2/den,G);
o{end+1} = sprintf('   Xt=%g Xc=%g Yt=%g Yc=%g S=%g MPa   a1=%g a2=%g [1e-6/K]  b1=%g b2=%g', ...
    M.Xt(i),M.Xc(i),M.Yt(i),M.Yc(i),M.S(i),1e6*M.a1(i),1e6*M.a2(i),M.b1(i),M.b2(i));
o{end+1} = sprintf('   Tg0 = %g C  (0 = no degradation)',M.Tg0(i));
if R.Me.Ez(i) > 0, o{end+1} = sprintf('   SANDWICH CORE: Ez=%g GPa  G13=%g G23=%g GPa  cell size %g mm (0 = solid)',R.Me.Ez(i),R.Me.G13(i),R.Me.G23(i),R.Me.cell(i)); end
if H.on && H.degrade
    o{end+1} = sprintf('   environment-adjusted (retention %.3f, wet Tg %.1f C): E2=%.3f G12=%.3f GPa  Yt=%.1f Yc=%.1f S=%.1f MPa', ...
        H.factor(i),H.Tgw(i),R.Me.E2(i),R.Me.G12(i),R.Me.Yt(i),R.Me.Yc(i),R.Me.S(i));
end
end
