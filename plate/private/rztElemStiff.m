function Ke = rztElemStiff(dx,dy,C,S)
% Module: plate (private)  |  used by: plateSolve
% stiffness (28 x 28) of the refined zigzag element (roadmap D5): the 20 FSDT DOF of plateB [u v w bx by per node], then
% [psix psiy] per node. Membrane, bending and zigzag gradients from the bilinear shape functions; the shear strains
% gx + beta psix use the MITC4 tying of plateB for both terms, so the zigzag cannot lock the thin plate.
hx = dx/2; hy = dy/2; g = 1/sqrt(3); Ke = zeros(28);
[Na,~,~] = shp(0,-1,hx,hy); [Nc,~,~] = shp(0,1,hx,hy); [Nd,~,~] = shp(-1,0,hx,hy); [Nb,~,~] = shp(1,0,hx,hy);   % tying points
for xi = [-g g]
    for et = [-g g]
        [Bmb,Bs] = plateB(xi,et,hx,hy); [~,Nx,Ny] = shp(xi,et,hx,hy);
        Bz = zeros(4,8); Bp = zeros(2,8);
        for i = 1:4
            Bz(1,2*i-1) = Nx(i); Bz(2,2*i) = Ny(i); Bz(3,2*i-1) = Ny(i); Bz(4,2*i) = Nx(i);
            Bp(1,2*i-1) = 0.5*(1 - et)*Na(i) + 0.5*(1 + et)*Nc(i);
            Bp(2,2*i) = 0.5*(1 - xi)*Nd(i) + 0.5*(1 + xi)*Nb(i);
        end
        B10 = [Bmb zeros(6,8); zeros(4,20) Bz]; B4 = [Bs zeros(2,8); zeros(2,20) Bp];
        Ke = Ke + (B10'*C*B10 + B4'*S*B4)*hx*hy;
    end
end
Ke = (Ke + Ke')/2;
end
