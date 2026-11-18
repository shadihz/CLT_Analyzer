function [X,Q] = blGrid(a,b,nx,ny)
[xg,yg] = ndgrid(linspace(0,a,nx+1),linspace(0,b,ny+1)); X = [xg(:) yg(:)]; id = reshape(1:numel(xg),nx+1,ny+1);
Q = zeros(nx*ny,4); e = 0;
for j = 1:ny, for i = 1:nx, e = e + 1; Q(e,:) = [id(i,j) id(i+1,j) id(i+1,j+1) id(i,j+1)]; end, end
end
