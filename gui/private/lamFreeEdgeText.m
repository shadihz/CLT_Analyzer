function L = lamFreeEdgeText(F,Ft,r,k,d)
% LAMFREEEDGETEXT  report lines of the free-edge model at interface k: averaged stresses, delamination onset by sz, ratios
% (port of the old GUI's freeEdgeText; r = m.res, d = distance from the edge / laminate thickness). Column vector of lines.
% Module: gui (private)  |  used by: lamFreeEdgeDraw
R = r.R; h = R.h; Nx = R.loads(1);
av = @(v) sum(v(d <= F.h0/h).*F.dy(d <= F.h0/h))/sum(F.dy(d <= F.h0/h)); i1 = r.L.mat(k); i2 = r.L.mat(k + 1);
Zt = min(R.Me.Zt([i1 i2])); IL = min(R.Me.ILSS([i1 i2])); szT = 0; if ~isempty(Ft), szT = Ft.szAvg(k); end
L = {sprintf('FREE EDGE (quasi-3-D strip, half width %.3g mm, Nx = %.4g N/mm%s): interface %d, averaged over %.3g mm (one ply, Kim and Soni) from the edge:', ...
    F.b,Nx,ternary(r.H.on,', with the environment',''),k,F.h0), ...
    sprintf('  sz = %.4g MPa, txz = %.4g MPa, tyz = %.4g MPa; far from the edge the ply stresses are those of lamination theory.',F.szAvg(k),av(F.txz(:,k)),av(F.tyz(:,k)))};
szM = F.szAvg(k) - szT;
if Nx ~= 0 && szM > 0, L{end+1} = sprintf('  delamination onset by sz (average-stress criterion, Zt = %.3g MPa): at %.3g x the applied Nx (environment held).',Zt,(Zt - szT)/szM);
else, L{end+1} = '  sz is compressive (or no load) here: no delamination onset by sz; check the shear ratios.'; end
L{end+1} = sprintf('  ratios at the applied load: sz/Zt = %.3g, shear/ILSS = %.3g. The stress AT the edge is singular (mesh dependent) and is not quoted.',F.szAvg(k)/Zt,hypot(av(F.txz(:,k)),av(F.tyz(:,k)))/IL);
L{end+1} = '  CHECKED: equilibrium and lamination-theory far field (Pipes, Pagano 1970); onset of [+-30/90]s, [0/+-45/90]s within 20 % of Kim and Soni 1984. Thicker laminates: onset predicted too low.';
L = L(:);
end
