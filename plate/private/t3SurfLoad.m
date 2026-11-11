function fe = t3SurfLoad(N,xy,sl,tol)
% Module: plate (private)  |  used by: t3Element, t3pElement
% surface loads of a 3-node triangle at one integration point (15 x 1, per unit area): the rows of sl [qx qy qz x1 y1 x2 y2] whose
% rectangle holds the point, on u v w with the corner shape functions N
fe = zeros(15,1); if isempty(sl), return; end
xg = N*xy(:,1); yg = N*xy(:,2);
in = xg >= sl(:,4) - tol & xg <= sl(:,6) + tol & yg >= sl(:,5) - tol & yg <= sl(:,7) + tol;
fe = reshape([sum(sl(in,1:3),1)'*N; zeros(2,3)],[],1);
end
