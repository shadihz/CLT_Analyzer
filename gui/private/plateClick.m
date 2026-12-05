function p = plateClick(p,mode,x,y,o)
% PLATECLICK  the plate inputs p after a click at (x, y) on the Analysis > Plate preview (pure; old GUI onPlateClick, clickOnPlate,
% clickSnap, clickEdit, triClickVertex, triDragEnd, triNewOutline). mode: 'support' (point support of type o.type), 'delete'
% (nearest support), 'load' (point load), 'vertex' (add an outline vertex), 'move' (the outline vertex nearest to o.from goes to
% the click), 'new' (empty free outline), anything else: no change. o.snap: snap to the grid nodes. A support, delete or load
% click outside the plate changes nothing.
% Module: gui (private)  |  used by: plateClickCb
if any(strcmp(mode,{'new','vertex','move'})), p = plateClickVertex(p,mode,x,y,o); return; end
if ~any(strcmp(mode,{'support','delete','load'})) || ~plateOnPlate(p,x,y), return; end
[x,y] = plateClickSnap(p,mode,x,y,o.snap);
p = plateClickEdit(p,mode,x,y,o);
end
