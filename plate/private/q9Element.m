function [Ke,fe] = q9Element(xy,PQ,NMv,sl,tol)
% Module: plate (private)  |  used by: plateQuadAssemble
% stiffness and load vector of one 9-node MITC9 element (xy 9 x 2), 3 x 3 Gauss points: bending-membrane and transverse shear
% stiffness, hygrothermal resultants, surface loads whose rectangle holds the Gauss point (as quadElement for the 4-node element)
g = sqrt(3/5); gp = [-g 0 g]; gw = [5 8 5]/9; Ke = zeros(45); fe = zeros(45,1);
for i = 1:3
    for j = 1:3
        [B,Bs,dJ,N] = plateQ9B(xy,gp(i),gp(j)); w = gw(i)*gw(j)*dJ;
        Ke = Ke + w*(B'*PQ.ABD*B + Bs'*PQ.As*Bs); fe = fe + w*(B'*NMv);
        if ~isempty(sl)
            xg = N*xy(:,1); yg = N*xy(:,2);
            in = xg >= sl(:,4) - tol & xg <= sl(:,6) + tol & yg >= sl(:,5) - tol & yg <= sl(:,7) + tol;
            fe = fe + w*reshape([sum(sl(in,1:3),1)'*N; zeros(2,9)],[],1);
        end
    end
end
end
