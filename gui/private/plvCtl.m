function h = plvCtl(fig,g,tag,items,data)
% PLVCTL  a dropdown (items, data) or, with empty data, a check box with the text items, of the field-map page; a change goes to
% plvEdit (state, then redraw).
% Module: gui (private)  |  used by: plvPage
cb = guarded(fig,@() plvEdit(fig,tag));
if isempty(data), h = uicheckbox(g,'Tag',tag,'Text',items,'ValueChangedFcn',cb); return; end
h = uidropdown(g,'Tag',tag,'Items',items,'ItemsData',data,'ValueChangedFcn',cb);
end
