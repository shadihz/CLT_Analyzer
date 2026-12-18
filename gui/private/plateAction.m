function plateAction(fig,act)
% PLATEACTION  the buttons of the plate tabs: supports (preset, clear, add edge / point, duplicate, delete), cutouts and outline
% vertices, loads (old GUI applyPreset, addEdgeC, addPointC, dupC, clearC, addCutout, cutPreset, triVertex, addPointLoad,
% addPatchLoad, addEdgeLoad, delRows); selections come from the tables (appdata plSel_<Tag>).
% Module: gui (private)  |  used by: plateTabShape, plateTabSupports, plateTabLoads
m = getappdata(fig,'model'); sel = @(t) plateSel(fig,t);
switch act
    case {'preset','clearC','addEdge','addPointC','dupC','delC'}
        m.plate.constraints = plateActC(m.plate,act,get(findall(fig,'Tag','v3PlPreset'),'Value'),sel('v3PlCons')); tag = 'v3PlCons';
    case {'addRect','addHole','delCut','cutPreset'}
        m.plate.cutouts = plateActCut(m.plate,act,get(findall(fig,'Tag','v3PlCutPreset'),'Value'),sel('v3PlCuts')); tag = 'v3PlCuts';
        set(findall(fig,'Tag','v3PlCutPreset'),'Value',0);
    case {'addMass','addMassPatch','delMass'}
        m.plate.masses = plateActMass(m.plate,act,sel('v3PlMass')); tag = 'v3PlMass';
    case {'addZone','delZone'}
        m.plate.zones = plateActZone(m.plate,act,sel('v3PlZones')); tag = 'v3PlZones';
    case {'addVertex','delVertex'}
        m.plate.outline = plateActVertex(m.plate.outline,act); tag = 'v3PlOutline';
    otherwise
        m.plate = plateActLoad(m.plate,act,sel('v3PlPts'),sel('v3PlDist')); tag = 'v3PlPts';
end
setappdata(fig,['plSel_' tag],[]);
plateChanged(fig,m,tag);
end
