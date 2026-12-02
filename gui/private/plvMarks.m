function plvMarks(ax,Cn,V,faces)
% PLVMARKS  markers at the largest and smallest nodal value of the drawn faces (old GUI drawTrueDeformed, Min/max box).
% Module: gui (private)  |  used by: plvTrue
used = false(numel(Cn),1); used(faces(:)) = true; Cu = Cn(:); Cu(~used) = NaN; [vmx,imx] = max(Cu); [vmn,imn] = min(Cu);
plot3(ax,V(imx,1),V(imx,2),V(imx,3),'^','MarkerSize',9,'MarkerFaceColor','w','MarkerEdgeColor','k','DisplayName',sprintf('max %.4g',vmx));
plot3(ax,V(imn,1),V(imn,2),V(imn,3),'v','MarkerSize',9,'MarkerFaceColor','k','MarkerEdgeColor','w','DisplayName',sprintf('min %.4g',vmn));
end
