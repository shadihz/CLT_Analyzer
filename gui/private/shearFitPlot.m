function shearFitPlot(dt,G,ro,nm)
% SHEARFITPLOT  window 'Shear law fit' (Tag shearFitFig): the data, the Ramberg-Osgood fit and the linear law (old GUI's fitShearGui).
% Module: gui (private)  |  used by: libShearFit
if size(dt,2) == 3, dt = [dt(:,2) - dt(:,3), dt(:,1)/2]; end
f = findall(0,'Type','figure','Tag','shearFitFig'); if isempty(f), f = uifigure('Name','Shear law fit','Tag','shearFitFig','Position',[200 200 520 380]); end
ax = findall(f,'Type','axes'); if isempty(ax), ax = uiaxes(f,'Position',[10 10 500 360]); end
gp = linspace(0,max(dt(:,1))*1.05,200)'; plot(ax,100*dt(:,1),dt(:,2),'o',100*gp,shearLaw(gp,G,ro),'-',100*gp,G*gp,':','LineWidth',1.4);
ylim(ax,[0 1.15*max(dt(:,2))]); xlabel(ax,'shear strain gamma_{12} [%]'); ylabel(ax,'tau_{12} [MPa]'); grid(ax,'on');
legend(ax,{'data',sprintf('Ramberg-Osgood K = %.1f MPa, n = %.2f',ro),'linear (G12)'},'Location','southeast'); title(ax,nm,'Interpreter','none');
end
