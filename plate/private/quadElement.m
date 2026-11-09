function [Ke,fe] = quadElement(xy,PQ,NMv,sl,tol)
% Module: plate (private)  |  used by: plateQuadAssemble
% stiffness and load vector of one quadrilateral (corners xy, 4 x 2), 2 x 2 Gauss points: bending-membrane and shear stiffness,
% hygrothermal resultants, surface loads whose rectangle holds the Gauss point
g = 1/sqrt(3); Ke = zeros(20,20); fe = zeros(20,1);
for xi = [-g g]
    for et = [-g g]
        [B,Bs,dJ] = plateQuadB(xy,xi,et); Ke = Ke + dJ*(B'*PQ.ABD*B + Bs'*PQ.As*Bs); fe = fe + dJ*(B'*NMv);
        if ~isempty(sl)
            N = plateQuadShape(xi,et); xg = N*xy(:,1); yg = N*xy(:,2);
            in = xg >= sl(:,4) - tol & xg <= sl(:,6) + tol & yg >= sl(:,5) - tol & yg <= sl(:,7) + tol;
            qg = sum(sl(in,1:3),1);
            for i = 1:4, fe(5*(i-1) + (1:3)) = fe(5*(i-1) + (1:3)) + qg'*N(i)*dJ; end
        end
    end
end
end
