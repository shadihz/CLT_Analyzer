function [quad,mesh,E,nx,ny,Gqx,Gqy] = recoverMesh(Res)
% Module: plate (private)  |  used by: plateRecover
% mesh of a plate result: quadrilateral (plateSolveQ, with centroid gradient operators Gqx, Gqy) or structured grid (nx x ny)
quad = isfield(Res,'quad') && Res.quad;           % result of plateSolveQ (general quadrilateral mesh)
Gqx = []; Gqy = [];
if quad
    mesh = Res.mesh; E = mesh.E; nx = 0; ny = 0; mesh.xcE = mesh.xc(:); mesh.ycE = mesh.yc(:);
    if isfield(mesh,'Gq'), Gqx = mesh.Gq.x; Gqy = mesh.Gq.y; else, [Gqx,Gqy] = plateQuadGradient(mesh); end
else
    nx = Res.nx; ny = Res.ny; E = nx*ny;
    if isfield(Res,'mesh'), mesh = Res.mesh; else, mesh = plateMesh(struct('a',Res.a,'b',Res.b,'nx',nx,'ny',ny)); end
end
end
