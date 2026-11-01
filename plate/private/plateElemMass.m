function Me = plateElemMass(dx,dy,I)
% Module: plate (private)  |  used by: plateSolve
% consistent mass matrix of the 4-node element, DOFs [u v w bx by]
hx = dx/2; hy = dy/2; g = 1/sqrt(3);
Ml = [I(1) 0 0 I(2) 0; 0 I(1) 0 0 I(2); 0 0 I(1) 0 0; I(2) 0 0 I(3) 0; 0 I(2) 0 0 I(3)];
Me = zeros(20);
for xi = [-g g]
    for et = [-g g]
        N = shp(xi,et,hx,hy);
        Me = Me + kron(N'*N,Ml)*hx*hy;
    end
end
Me = (Me + Me')/2;
end
