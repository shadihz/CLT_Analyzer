function [gp,c0] = rectPoints(hx,hy)
% Module: plate (private)  |  used by: plateNLAssemble
% integration data of the 4-node rectangle (half sizes hx, hy) in the form nlShearTangent takes (roadmap X44): gp(q) for the 2 x 2
% Gauss points (B 6 x 20, G1 / G2 = rows of w,x / w,y, weight hx hy) and c0 at the centre
g = 1/sqrt(3); xe = [-g -g g g 0; -g g -g g 0];
for k = 1:5
    B = plateB(xe(1,k),xe(2,k),hx,hy); [~,Nx,Ny] = shp(xe(1,k),xe(2,k),hx,hy); G1 = zeros(1,20); G2 = G1; G1(3:5:20) = Nx; G2(3:5:20) = Ny;
    p = struct('B',B,'G1',G1,'G2',G2,'w',hx*hy);
    if k < 5, gp(k) = p; else, c0 = p; end %#ok<AGROW>
end
end
