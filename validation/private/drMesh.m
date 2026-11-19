function m = drMesh(a,b,nx,ny,typ,dist)
% general mesh of the rectangle 0..a x 0..b for group DR (roadmap X44): typ 4 (MITC4) or 9 (MITC9) on an nx x ny grid whose interior
% nodes move by up to dist times the element size (fixed seed), typ 3 (MITC3) or 33 (MITC3+) on a triangle mesh of size a/nx
if typ == 3 || typ == 33
    m = plateTriMesh([0 0; a 0; a b; 0 b],{},a/nx); m.plus = typ == 33; return;
end
[X,Q] = blGrid(a,b,nx,ny); in = X(:,1) > 1e-9 & X(:,1) < a - 1e-9 & X(:,2) > 1e-9 & X(:,2) < b - 1e-9;
s = rng(5); X(in,:) = X(in,:) + dist*[a/nx b/ny].*(2*rand(nnz(in),2) - 1); rng(s);
m = plateQuadMesh(X,Q); if typ == 9, m = plateQuad9(m); end
end
