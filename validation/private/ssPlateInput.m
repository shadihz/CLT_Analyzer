function P = ssPlateInput(R,L,a,b,nx,ny,type)
% Module: validation (private)  |  used by: runValidation, runSmokeTest
% plate input of plateSolve: constraint type (default simply supported hard) on all four edges, no loads
if nargin < 7, type = 'Simply supported (hard)'; end
P.a = a; P.b = b; P.nx = nx; P.ny = ny; P.ABD = R.ABD; P.As = shearStiffness(R,L,5/6);
xy = [0 0 0 b; a 0 a b; 0 0 a 0; 0 b a b]; orient = 'vvhh';
P.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for k = 1:4
    P.cons(end+1) = struct('x1',xy(k,1),'y1',xy(k,2),'x2',xy(k,3),'y2',xy(k,4), ...
        'dof',typeFlags(type,orient(k)),'row',k);
end
P.press = zeros(0,5); P.pts = zeros(0,7); P.ipatch = zeros(0,6); P.lines = zeros(0,6);
P.NM = zeros(6,1); P.stab = true; P.analysis = 'static'; P.nmodes = 3; P.I = [0 0 0];
end
