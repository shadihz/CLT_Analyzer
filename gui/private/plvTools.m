function plvTools(fig,g)
% PLVTOOLS  rows 5-6 of the field-map page: path (two points) and query point with their buttons; animation (Play, Stop, frames,
% fps, Export).
% Module: gui (private)  |  used by: plvPage
r = plvRow(g,9);
for t = {'v3PlPx1','x1';'v3PlPy1','y1';'v3PlPx2','x2';'v3PlPy2','y2'}', plvNum(fig,r,t{1},t{2},[-Inf Inf]); end
uibutton(r,'Text','Plot field along path','Tag','v3PlPath','ButtonPushedFcn',guarded(fig,@() plvPath(fig)));
plvNum(fig,r,'v3PlQx','query x',[-Inf Inf]); plvNum(fig,r,'v3PlQy','query y',[-Inf Inf]);
uibutton(r,'Text','Query node / element','Tag','v3PlQuery','ButtonPushedFcn',guarded(fig,@() plvQuery(fig)));
uidropdown(r,'Tag','v3PlMapClick','Items',{'Click on map: probe','Click on map: query','Click on map: no action'},'ItemsData',{'probe','query','none'});
r = plvRow(g,5);
uibutton(r,'Text','Play','Tag','v3PlPlay','ButtonPushedFcn',guarded(fig,@() plvAnim(fig,false)), ...
    'Tooltip','Mode: one cycle; buckling: growth; static: load ramp (large deflection: the solved steps; transient: the time history)');
uibutton(r,'Text','Stop','Tag','v3PlStop','ButtonPushedFcn',@(~,~) setappdata(fig,'plAnimStop',true));
plvNum(fig,r,'v3PlFrames','frames',[2 400]); plvNum(fig,r,'v3PlFps','fps',[1 60]);
uibutton(r,'Text','Export GIF / MP4...','Tag','v3PlExport','ButtonPushedFcn',guarded(fig,@() plvExport(fig)));
end
