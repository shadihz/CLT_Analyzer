function envAdvancedBlock(fig,gE)
% ENVADVANCEDBLOCK  the folded block of step 2 (row 4 of gE, height 0 until unfolded): gradient, moisture through the thickness,
% relative humidity, exposure time, wet faces, degradation.
% Module: gui (private)  |  used by: guiStepLoads
b = uigridlayout(gE,[3 1],'Tag','v3EnvAdvBlock'); b.Layout.Row = 4; b.RowHeight = {'fit','fit','fit'}; b.BackgroundColor = [0.97 0.98 0.99];
envRow(fig,uigridlayout(b,[2 3]),{'Top minus bottom T [K] (0 = uniform)','v3EnvDTz',[-Inf Inf];'Relative humidity [%]','v3EnvRH',[0 100]; ...
    'Exposure [days]','v3EnvDays',[0 Inf]});
c = uigridlayout(b,[2 2]); c.RowHeight = {'fit','fit'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Moisture through the thickness'); uilabel(c,'Text','Wet faces (the others sealed)');
uidropdown(c,'Tag','v3EnvMoist','Items',{'uniform (moisture above)','diffusion (moisture above = initial)'},'ItemsData',{'uniform','diffusion'}, ...
    'ValueChangedFcn',guarded(fig,@() loadsEdit(fig,'v3EnvMoist')));
uidropdown(c,'Tag','v3EnvFaces','Items',{'both','top','bottom'},'ValueChangedFcn',guarded(fig,@() loadsEdit(fig,'v3EnvFaces')));
envBox(fig,b,'Degrade matrix-dominated properties (E2, G12, G13, G23, Yt, Yc, S) with T and M (Chamis, per-material Tg0)','v3EnvDeg');
end
