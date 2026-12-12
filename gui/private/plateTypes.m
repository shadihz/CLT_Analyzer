function T = plateTypes()
% PLATETYPES  the fixed lists of the plate inputs (as in the old GUI): constraint types and regions, support presets, cutout
% shapes, distributed-load types, edges.
% Module: gui (private)  |  used by: plate input and text functions
T.ctypes = {'Simply supported (hard)','Pinned / soft SS (w only)','Clamped','Fixed (all DOF)', ...
    'Symmetry plane','Roller (in-plane normal)','In-plane fixed (u,v)', ...
    'Rigid edge (prescribed u, v)','Rigid edge (normal only)','Rigid rail (free rotation)','Free (no constraint)','Custom (use DOF flags)'};
T.cregions = {'Left edge (x=0)','Right edge (x=a)','Bottom edge (y=0)','Top edge (y=b)','Segment / point'};
T.presets = {'All edges simply supported (SSSS)','All edges clamped (CCCC)','Cantilever: left edge fixed', ...
    'Left & right edges simply supported','Left clamped, right simply supported','Four corner point supports'};
T.cutShapes = [{'Rectangle','Circle','V-notch','V-notch left','V-notch right','V-notch bottom','V-notch top'} compose('V-notch on outline edge %d',1:8)];
T.qtypes = {'Pressure patch (qz [MPa])','In-plane patch (qx,qy [MPa])','Edge line load (q [N/mm])'};
T.edges = {'Left','Right','Bottom','Top'};
end
