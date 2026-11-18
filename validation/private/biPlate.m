function P = biPlate(R,L,a,b,nx,ny,ro)
% free plate held at three points (rigid motions only), no loads; nonlinear shear law ro per material row ([] = linear)
P.a = a; P.b = b; P.nx = nx; P.ny = ny; P.ABD = R.ABD; P.As = shearStiffness(R,L,5/6);
P.cons = struct('x1',{0,a,0},'y1',{0,0,b},'x2',{0,a,0},'y2',{0,0,b},'dof',{logical([1 1 1 0 0]),logical([0 1 1 0 0]),logical([0 0 1 0 0])},'row',{1,2,3});
P.press = zeros(0,5); P.pts = zeros(0,7); P.ipatch = zeros(0,6); P.lines = zeros(0,6);
P.NM = zeros(6,1); P.stab = false; P.analysis = 'static'; P.nmodes = 3; P.I = [0 0 0];   % the points hold the rigid motions: no springs
if ~isempty(ro), P.sec = struct('R',R,'L',L,'ro',ro,'steps',10); end
end
