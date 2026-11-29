function libAction(fig,lib,act)
% LIBACTION  library window buttons: 'add' (library material to the project), 'new' (blank material, schema defaults),
% 'remove' (from the project; refused while a layer uses it), 'import' (CSV / PDF), 'mine' (save to my library).
% Module: gui (private)  |  used by: guiMaterialLibrary, libFormPanel
m = getappdata(fig,'model'); nm = get(findall(lib,'Tag','libList'),'Value'); msg = '';
switch act
    case 'add'
        if ~ischar(nm) || strcmp(getappdata(lib,'scope'),'project'), return; end
        [m,a,s] = modelAddLibrary(m,{nm}); msg = sprintf('%d material(s) added from library (%d already in project). Check Tg0 and strengths.',a,s);
    case 'new'
        [m,nm] = libNewMaterial(m);
    case 'remove'
        m = libRemove(m,nm,getappdata(lib,'scope'));
    case 'import'
        [m,msg,nm] = matImport(m,get(findall(lib,'Tag','matBasis'),'Value')); if isempty(msg), return; end
    otherwise
        setStatus(fig,matSaveMine(m),'ok'); libList(fig,lib); return
end
setappdata(fig,'model',m);
libScope(fig,lib,'project'); libList(fig,lib,nm);                  % a removed name falls back to the first material
refreshLaminate(fig);
if ~isempty(msg), setStatus(fig,msg,'ok'); end
end
