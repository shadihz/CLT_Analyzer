function h = plCtl(fig,g,label,tag,kind,arg)
% PLCTL  one labelled input of the plate tabs in grid g (label, then the control in the next cell); kind 'num' (arg = limits),
% 'drop' (arg = {items, itemsData}), 'text' or 'box' (label = the box text, one cell). Every control writes the model by modelEdit.
% Module: gui (private)  |  used by: plateTabShape, plateTabLoads, plateTabSolve, plateAdvBlock, guiStudies
cb = guarded(fig,@() modelEdit(fig,tag));
switch kind
    case 'box', h = uicheckbox(g,'Text',label,'Tag',tag,'ValueChangedFcn',cb); return
    case 'num', uilabel(g,'Text',label); h = uieditfield(g,'numeric','Tag',tag,'Limits',arg,'ValueChangedFcn',cb);
    case 'text', uilabel(g,'Text',label); h = uieditfield(g,'text','Tag',tag,'ValueChangedFcn',cb);
    otherwise,  uilabel(g,'Text',label); h = uidropdown(g,'Tag',tag,'Items',arg{1},'ItemsData',arg{2},'ValueChangedFcn',cb);
end
end
