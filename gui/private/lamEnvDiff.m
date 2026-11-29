function lamEnvDiff(ax,env,c,names,cols,styles)
% LAMENVDIFF  envelope view 3: capacity of every criterion relative to the selected one c over the load direction.
% Module: gui (private)  |  used by: lamEnvelope
psi = env{1}.psi; ref = env{c}.rad;
for cc = [1:c-1, c+1:7]
    plot(ax,psi,100*(env{cc}.rad./ref - 1),styles{cc},'Color',cols(cc,:),'LineWidth',1.8,'DisplayName',names{cc});
end
h0 = yline(ax,0,'k-'); h0.HandleVisibility = 'off';
axis(ax,'normal'); xlim(ax,[0 360]); grid(ax,'on'); box(ax,'on'); styleLegend(ax,3);
xlabel(ax,'load direction angle in the (Nx,Ny) plane [deg]'); ylabel(ax,'capacity relative to the selected criterion [%]');
title(ax,sprintf('Difference to "%s" (0 %% = identical)',names{c}),'Interpreter','none'); hold(ax,'off');
end
