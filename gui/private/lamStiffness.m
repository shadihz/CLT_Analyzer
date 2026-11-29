function lamStiffness(axL,axP,tbl,R,L,M,H)
% LAMSTIFFNESS  effective laminate constants against the direction (line plot and polar plot of E) and the constants table.
% Module: gui (private)  |  used by: resultsView
psi = 0:5:180; n = numel(psi); Ex = zeros(1,n); Exf = Ex; Gx = Ex; nx = Ex;
for q = 1:n
    Ri = cltAnalyze(M,L,zeros(6,1),-psi(q),H);           % direction psi <=> rotate the laminate by -psi
    Ex(q) = Ri.Ex/1e3; Exf(q) = Ri.Exf/1e3; Gx(q) = Ri.Gxy/1e3; nx(q) = Ri.nuxy;
end
ax = axL; cE = lines(4);
yyaxis(ax,'left'); cla(ax); yyaxis(ax,'right'); cla(ax); yyaxis(ax,'left'); hold(ax,'on');
plot(ax,psi,Ex,'-','Color',cE(1,:),'LineWidth',1.8,'DisplayName','E membrane [GPa]');
plot(ax,psi,Exf,'--','Color',cE(2,:),'LineWidth',1.8,'DisplayName','E flexural [GPa]');
plot(ax,psi,Gx,'-','Color',cE(3,:),'LineWidth',1.8,'DisplayName','G membrane [GPa]');
ylabel(ax,'Modulus [GPa]'); ylim(ax,anchoredLimits([Ex Exf Gx],0));
yyaxis(ax,'right'); hold(ax,'on');
plot(ax,psi,nx,':','Color',cE(4,:),'LineWidth',2,'DisplayName','Poisson ratio nu_xy [-] (right axis)');
ylabel(ax,'Poisson ratio [-]'); ylim(ax,[min(0,1.1*min(nx)) max(0.5,1.1*max(nx))]);
try, ax.YAxis(1).Color = [0 0 0]; ax.YAxis(2).Color = cE(4,:); catch, end %#ok<NOCOMMA>
yyaxis(ax,'left'); xlabel(ax,'Direction from the laminate x-axis [deg]'); grid(ax,'on'); box(ax,'on'); xlim(ax,[0 180]);
title(ax,'Effective laminate constants vs. direction'); styleLegend(ax,4); hold(ax,'off');
ax = axP; cla(ax); hold(ax,'on');
p2 = [psi psi+180]; E2 = [Ex Ex]; E3 = [Exf Exf]; lm = 1.1*max([E2 E3]);
plot(ax,E2.*cosd(p2),E2.*sind(p2),'-','Color',cE(1,:),'LineWidth',2,'DisplayName','E membrane');
plot(ax,E3.*cosd(p2),E3.*sind(p2),'--','Color',cE(2,:),'LineWidth',1.6,'DisplayName','E flexural');
plot(ax,[0 lm],[0 0],'k:','HandleVisibility','off'); plot(ax,[0 0],[0 lm],'k:','HandleVisibility','off');
axis(ax,'equal'); grid(ax,'on'); box(ax,'on'); xlabel(ax,'E along x [GPa]'); ylabel(ax,'E along y [GPa]');
title(ax,'Directional Young''s modulus'); styleLegend(ax,2); hold(ax,'off');
tbl.Data = {'Ex membrane [GPa]',round(R.Ex/1e3,3); 'Ey membrane [GPa]',round(R.Ey/1e3,3); 'Gxy membrane [GPa]',round(R.Gxy/1e3,3); ...
    'nu_xy [-]',round(R.nuxy,4); 'nu_yx [-]',round(R.nuyx,4); 'Ex flexural [GPa]',round(R.Exf/1e3,3); 'Ey flexural [GPa]',round(R.Eyf/1e3,3); ...
    'Gxy flexural [GPa]',round(R.Gxyf/1e3,3); 'nu_xy flexural [-]',round(R.nuxyf,4); 'alpha_x [1e-6/K]',round(1e6*R.alphaLam(1),3); ...
    'alpha_y [1e-6/K]',round(1e6*R.alphaLam(2),3); 'Thickness h [mm]',round(R.h,4)};
end
