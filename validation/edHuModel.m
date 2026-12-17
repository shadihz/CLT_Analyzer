function m = edHuModel(arc)
% GUI model of the Hu 1995 plate (as dsHu): [90/0]2s, 101.6 mm square, w held on the edges, u, v at (0,0), v at (a,0), edge load
% 95 kN/cm on both x edges, 16 x 16 grid, large deflection with finite strain, imperfection 0.00816 mm, 40 steps; arc = the path
% Module: validation  |  used by: v_ED, v_EF, runGuiTest (X102 stage B)
m = modelNew(); S = materialSchema(); j = @(p) find(strcmp({S.prop},p)) + 1; r = m.mats(1,:); r{1} = 'Hu 1995 graphite/epoxy (ED11)';
r{j('E1')} = 138; r{j('E2')} = 14.5; r{j('G12')} = 5.86; r{j('G13')} = 5.86; r{j('G23')} = 3.52; r{j('nu12')} = 0.21;
ang = [90 0 90 0 0 90 0 90]; m.mats = r; m.layers = [repmat(r(1),8,1) num2cell(ang(:)) repmat({1.02},8,1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = 101.6; m.plate.a = a; m.plate.b = a; m.plate.nx = 16; m.plate.ny = 16; m.plate.p = 0;
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))]; w = [0 0 1 0 0];
m.plate.constraints = [C('Pinned / soft SS (w only)','Left edge (x=0)',[0 0 0 a],w); C('Pinned / soft SS (w only)','Right edge (x=a)',[a 0 a a],w); ...
    C('Pinned / soft SS (w only)','Bottom edge (y=0)',[0 0 a 0],w); C('Pinned / soft SS (w only)','Top edge (y=b)',[0 a a a],w); ...
    C('Custom (use DOF flags)','Segment / point',[0 0 0 0],[1 1 0 0 0]); C('Custom (use DOF flags)','Segment / point',[a 0 a 0],[0 1 0 0 0])];
m.plate.distLoads = {true,'Edge line load (q [N/mm])','Left',0,0,0,0,9500,0,0; true,'Edge line load (q [N/mm])','Right',0,0,0,0,-9500,0,0};
m.plate.nlin = struct('on',true,'steps',40,'imp',0.00816,'green',true,'arc',arc);
end
