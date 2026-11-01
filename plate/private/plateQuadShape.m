function [N,Nxi,Net] = plateQuadShape(xi,et)
% Module: plate (private)  |  used by: plateQuadB, plateQuadCov, plateQuadAssemble
% bilinear shape functions of the 4-node quadrilateral and their derivatives with respect to the natural coordinates (1 x 4 each);
% node order counter-clockwise from the corner (-1,-1).
XN = [-1 1 1 -1]; EN = [-1 -1 1 1];
N = 0.25*(1 + XN*xi).*(1 + EN*et); Nxi = 0.25*XN.*(1 + EN*et); Net = 0.25*EN.*(1 + XN*xi);
end
