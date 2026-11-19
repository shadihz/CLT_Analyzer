function [Bmb,tx,ty,G1,G2] = vkTerms(d,xi,et,hx,hy)
% Module: plate (private)  |  used by: nlShearTangent
% membrane-bending B (6 x 20) of the 4-node element at (xi, eta), the w-gradient rows G1, G2 (1 x 20) and the slopes
% tx = w,x, ty = w,y of the element displacements d (Eq x 20)
Bmb = plateB(xi,et,hx,hy); [~,Nx,Ny] = shp(xi,et,hx,hy); G1 = zeros(1,20); G2 = G1;
G1(3:5:20) = Nx; G2(3:5:20) = Ny; tx = d*G1'; ty = d*G2';
end
