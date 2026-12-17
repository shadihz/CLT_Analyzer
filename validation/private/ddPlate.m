function m = ddPlate(ang,t,cut)
% DDPLATE  GUI model of the LamSearch DD panel (500 x 150 mm, T300/5208, plies ang of thickness t) for buckling under Nx = -1 N/mm:
%   all edges w held (simply supported), u held on x = 0, v at one point; transverse shear moduli x 100 (classical limit, as group EB).
%   cut: rows of m.plate.cutouts (e.g. {true,'Circle',250,75,25,0}) or {}. Validation helper of plan DD (group EG, case studies).
m = modelNew(); m.mats = m.mats(1,:); S = materialSchema(); j = @(p) find(strcmp({S.prop},p)) + 1;
m.mats{j('G13')} = 100*m.mats{j('G12')}; m.mats{j('G23')} = 100*m.mats{j('G12')};
m.layers = [repmat(m.mats(1,1),numel(ang),1) num2cell(ang(:)) repmat({t},numel(ang),1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = 500; b = 150; m.plate.a = a; m.plate.b = b; m.plate.nx = 60; m.plate.ny = 18; m.plate.p = 0; m.plate.nmodes = 1;
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))]; w = [0 0 1 0 0];
m.plate.constraints = [C('Pinned / soft SS (w only)','Left edge (x=0)',[0 0 0 b],w); C('Roller (in-plane normal)','Left edge (x=0)',[0 0 0 b],[1 0 0 0 0]); ...
    C('Pinned / soft SS (w only)','Right edge (x=a)',[a 0 a b],w); C('Pinned / soft SS (w only)','Bottom edge (y=0)',[0 0 a 0],w); ...
    C('Pinned / soft SS (w only)','Top edge (y=b)',[0 b a b],w); C('Custom (use DOF flags)','Segment / point',[0 b/2 0 b/2],[0 1 0 0 0])];
m.plate.distLoads = {true,'Edge line load (q [N/mm])','Right',0,0,0,0,-1,0,0};
if ~isempty(cut), m.plate.cutouts = cut; m.plate.map(1) = 1; end
end
