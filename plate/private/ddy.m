function D = ddy(A,yc)
% Module: plate (private)  |  used by: plateRecover
% derivative along dimension 2 at the centroids yc, NaN-aware (see ddx)
D = ddx(A.',yc).';
end
