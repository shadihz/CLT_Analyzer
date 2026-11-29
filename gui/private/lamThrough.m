function lamThrough(ax,R,Sg,names,ttl)
% LAMTHROUGH  three stress components through the thickness, linear within each ply (jumps at the interfaces).
% Module: gui (private)  |  used by: lamStress
cla(ax); hold(ax,'on'); n = numel(R.layer)/2; cols = lines(3);
for q = 1:3
    X = [Sg(1:2:end,q)'; Sg(2:2:end,q)'; nan(1,n)]; Y = [R.z(1:end-1)'; R.z(2:end)'; nan(1,n)];
    plot(ax,X(:),Y(:),'Color',cols(q,:),'LineWidth',1.6,'DisplayName',names{q});
end
h0 = yline(ax,0,'k:'); h0.HandleVisibility = 'off';
styleLegend(ax,3); grid(ax,'on'); box(ax,'on');
xlabel(ax,'Stress [MPa]'); ylabel(ax,'z [mm]'); title(ax,ttl); hold(ax,'off');
end
