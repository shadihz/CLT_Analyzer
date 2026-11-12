function [P,grew] = gridStep(P,eta,etaG,target,o)
% Module: plate (private)  |  used by: plateMeshAdapt
% next grid of an adaptive round: element counts from the global error, every column / row of elements an equal share of the error
n = adaptCount([P.nx P.ny],@prod,etaG,target,o.maxEl); grew = prod(n) > P.nx*P.ny;
t = adaptLines({P.xs,P.ys},reshape(eta.^2,P.nx,P.ny),n,o.ratio);
P.nx = n(1); P.ny = n(2); P.xs = t{1}; P.ys = t{2};
end
