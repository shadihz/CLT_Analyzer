function plateTableEdit(fig,tag,ev)
% PLATETABLEEDIT  an edited cell of a plate table (Tag) into the model: constraint rows keep region, coordinates and DOF flags
% consistent, a cutout changed to a V-notch is placed on its edge (old GUI onEditC, onEditCut), then plateChanged.
% Module: gui (private)  |  used by: plateTabShape, plateTabSupports, plateTabLoads
m = getappdata(fig,'model'); t = findall(fig,'Tag',tag); f = plateTables(tag); m.plate.(f) = t.Data;
if strcmp(tag,'v3PlCons'), m.plate.constraints = plateEditC(m.plate,ev.Indices(1),ev.Indices(2)); end
if strcmp(tag,'v3PlCuts'), m.plate.cutouts = plateEditCut(m.plate,ev); end
plateChanged(fig,m,tag);
end
