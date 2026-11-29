function grp = libGroup(props)
% LIBGROUP  form tab of each material property: 1 Stiffness, 2 Strength, 3 Thermal & moisture, 4 Failure parameters.
% Module: gui (private)  |  used by: libFormPanel
grp = 4*ones(1,numel(props));
grp(ismember(props,{'E1','E2','G12','nu12','G13','G23','Ez','rho','cell'})) = 1;
grp(ismember(props,{'Xt','Xc','Yt','Yc','S','Zt','ILSS'})) = 2;
grp(ismember(props,{'a1','a2','b1','b2','Tg0'})) = 3;
end
