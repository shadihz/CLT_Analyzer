function layupCell(fig)
% LAYUPCELL  an edited cell of the layup table: the table into the model, then analyse.
% Module: gui (private)  |  used by: guiStepLayup
m = getappdata(fig,'model'); m.layers = get(findall(fig,'Tag','v3Layers'),'Data'); setappdata(fig,'model',m);
refreshLaminate(fig);
end
