function [Ke,fe] = t3Element(xy,PQ,NMv,sl,tol)
% Module: plate (private)  |  used by: plateQuadAssemble
% stiffness and load vector of one 3-node MITC3 element (xy 3 x 2): membrane-bending part exact with one point (constant strains),
% transverse shear and surface loads with the 3 edge-centre points (exact for the linear tied shear); loads as quadElement
rp = [.5 0; .5 .5; 0 .5]; [B,~,A] = plateT3B(xy,0,0);
Ke = A*(B'*PQ.ABD*B); fe = A*(B'*NMv);
for g = 1:3
    [~,Bs,~,N] = plateT3B(xy,rp(g,1),rp(g,2)); w = A/3;
    Ke = Ke + w*(Bs'*PQ.As*Bs);
    if ~isempty(sl)
        xg = N*xy(:,1); yg = N*xy(:,2);
        in = xg >= sl(:,4) - tol & xg <= sl(:,6) + tol & yg >= sl(:,5) - tol & yg <= sl(:,7) + tol;
        fe = fe + w*reshape([sum(sl(in,1:3),1)'*N; zeros(2,3)],[],1);
    end
end
end
