function [FI,SR] = q9PointFail(Res,U,R,L,F,NM,pts,vk)
% Module: plate (private)  |  used by: plateFailurePoints
% largest failure index FI and smallest strength ratio SR over all plies of the strains of displacement vector U at the natural points
% pts (k x 2) of every element of a nine-node mesh (vk: with the von Karman term); removed elements give NaN; F.tshear true: the
% transverse shear stresses enter the criteria (roadmap X77 stage B)
m = Res.mesh; E = m.E; np = size(pts,1); Ue = reshape(U(Res.edof),size(Res.edof));   % reshape: one element (1 x 45 index into a column) would give a column
e6 = zeros(E*np,6); gs = zeros(E*np,2); xy = zeros(E*np,2);
for p = 1:np
    N = plateQ9Shape(pts(p,1),pts(p,2));
    for e = 1:E
        r = (p - 1)*E + e; [s6,g2] = plateQ9Strain(m,e,Ue(e,:),pts(p,1),pts(p,2),vk); e6(r,:) = s6'; gs(r,:) = g2'; xy(r,:) = N*m.X(m.elems(e,:),:);
    end
end
if isfield(Res,'active'), e6(repmat(~Res.active(:),np,1),:) = NaN; end
if ~(isfield(F,'tshear') && F.tshear), gs = []; end
Rec = struct('xc',xy(:,1),'yc',xy(:,2));                          % positions (geometric length of the mechanism-based criterion)
[~,FIa,SRa] = recoverPlies(Rec,Res,R,L,F,NM,e6,[],[],[],gs);
FI = max(FIa(:)); SR = min(SRa(:));
end
