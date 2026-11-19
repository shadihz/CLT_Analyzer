function [e6,res6,zeta,Zf] = recoverStrain(Res,R,NM,mesh,quad,sx)
% Module: plate (private)  |  used by: plateRecover
% centroid strains e6 = [eps0 kappa] (nonlinear result: incl. the von Karman term) and resultants res6 = [N M] net of the
% hygrothermal ones; refined zigzag result (roadmap D5): zeta = [psix,x psiy,y psix,y psiy,x] and the zigzag functions Zf
Ue = edofU(Res.U,Res.edof);                   % E x 20
if isfield(Res,'e6c'), e6 = Res.e6c; elseif quad, e6 = plateQuadStrain(Ue,mesh); else, e6 = plateElemStrain(Ue,mesh); end
zeta = []; Zf = [];
if isfield(Res,'psx')
    nd4 = mesh.nodes; px = Res.psx(:); py = Res.psy(:); Zf = Res.rzt.Z.phi;
    gx_ = @(p) ((p(nd4(:,2)) - p(nd4(:,1))) + (p(nd4(:,3)) - p(nd4(:,4))))./(2*mesh.dxE);
    gy_ = @(p) ((p(nd4(:,4)) - p(nd4(:,1))) + (p(nd4(:,3)) - p(nd4(:,2))))./(2*mesh.dyE);
    zeta = [gx_(px) gy_(py) gy_(px) gx_(py)];
    res6 = [e6 zeta]*Res.rzt.C(1:6,:)' - NM(:)';
else
    res6 = e6*R.ABD' - NM(:)';              % [N;M] = ABD*e - hygrothermal resultants
end
if ~isempty(sx), res6 = sum(reshape(sx.ABDe,[],6,6).*permute(e6,[1 3 2]),3) - NM(:)'; end   % nonlinear shear: the ABD of each element
end
