function h = plvNum(fig,g,tag,tip,lim)
% PLVNUM  a numeric field of the field-map page (its meaning as placeholder and tooltip; empty allowed); a change goes to plvEdit.
% Module: gui (private)  |  used by: plvPage, plvTools
h = uieditfield(g,'numeric','Tag',tag,'Limits',lim,'AllowEmpty','on','Tooltip',tip,'ValueChangedFcn',guarded(fig,@() plvEdit(fig,tag)));
if isprop(h,'Placeholder'), h.Placeholder = tip; end         % Placeholder exists from R2021a on
end
