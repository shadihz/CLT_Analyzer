function lamApplied(ax,R)
% LAMAPPLIED  the applied (Nx, Ny) as a star, axis lines, equal axes and grid of an envelope plot.
% Module: gui (private)  |  used by: lamEnvelope, lamEnvironment
plot(ax,R.loads(1),R.loads(2),'kp','MarkerFaceColor','y','MarkerSize',12,'DisplayName','Applied (Nx,Ny)');
h2 = xline(ax,0,'k:'); h2.HandleVisibility = 'off';
h3 = yline(ax,0,'k:'); h3.HandleVisibility = 'off';
axis(ax,'equal'); grid(ax,'on'); box(ax,'on');
end
