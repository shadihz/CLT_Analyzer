function o = ptResponse(c,Res)
% PTRESPONSE  transient block, constrained DOFs, displacements, large-deflection or linearity note (old GUI ptResponse).
% Module: gui (private)  |  used by: modelPlateText
o = {};
if isfield(Res,'trans')
    tr = Res.trans;
    o{end+1} = sprintf('TRANSIENT RESPONSE (Newmark average acceleration, linear): history %s, duration %.4g s, end %.4g s, step %.3g s (T1/%.0f), first period T1 = %.4g s, damping %.3g %% (Rayleigh)',tr.hist,c.P.trans.td,tr.t(end),tr.dt,tr.T1/tr.dt,tr.T1,100*tr.zeta);
    o{end+1} = sprintf('  centre w: peak %.5g mm at t = %.4g s; static %.5g mm; dynamic amplification %.3g. The stresses and failure indices below are at the time of the peak.',tr.wpeak,tr.tpeak,tr.wst,abs(tr.wpeak/tr.wst));
end
o{end+1} = sprintf('Constrained DOFs: %d direct + %d interpolated (off-node) constraint rows',Res.nfixed,Res.nmpc);
[~,iw] = max(abs(Res.w(:))); [ia,ja] = ind2sub(size(Res.w),iw);
o{end+1} = sprintf('max |w| = %.5g mm at x = %.1f, y = %.1f   (w range %.4g ... %.4g)',abs(Res.w(iw)),Res.X(ia,ja),Res.Y(ia,ja),min(Res.w(:)),max(Res.w(:)));
o{end+1} = sprintf('max |u| = %.4g mm, max |v| = %.4g mm',max(abs(Res.u(:))),max(abs(Res.v(:))));
if isfield(Res,'nl') && ~isempty(c.resLin)
    o = [o ptLarge(c,Res)];
elseif ~isempty(c.lin) && c.lin.level > 0
    o{end+1} = ''; o{end+1} = ['*** ' c.lin.text ' ***'];
end
end
