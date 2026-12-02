function r = plvRow(g,n)
% PLVROW  a row grid with n equal cells inside grid g (the control rows of the field-map page).
% Module: gui (private)  |  used by: plvPage, plvTools
r = uigridlayout(g,[1 n]); r.Padding = [0 0 0 0]; r.ColumnSpacing = 6;
end
