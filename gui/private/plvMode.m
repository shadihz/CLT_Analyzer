function plvMode(fig,ax,Eg,s)
% PLVMODE  normalised mode shape in the 3-D view (old GUI drawEigMode). The title says that mode shapes have one 3-D view (the
% view choice applies to static results) and what an in-plane mode shows: |u, v|, not w (review finding V4).
% Module: gui (private)  |  used by: plv3D
plvEigDraw(ax,Eg,s.eig,plvAnimState(fig).f,false);
colormap(ax,jet(256)); clim(ax,[-1 1]); zlim(ax,[-1.1 1.1]); colorbar(ax);
xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); t = Eg.titles{s.eig}; z = 'normalised mode shape [-]';
if contains(t,'(in-plane)'), z = 'normalised |u, v| [-] (in-plane mode: w is about zero)'; end
zlabel(ax,z); nt = ''; if s.view3 ~= 1, nt = ' - mode shapes have one 3-D view'; end
title(ax,[t nt],'Interpreter','none');
end
