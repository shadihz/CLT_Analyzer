function [fint,KT] = plateNLAssemble(U,mesh,ABD,As,act,edof,sec)
% Module: plate (private)  |  used by: plateNLSolve, plateSolve
% Internal force vector and tangent stiffness of the plate for the displacement vector U, von Karman geometric nonlinearity
% (moderate rotations): membrane strain = B_m d + 1/2 [w,x^2; w,y^2; 2 w,x w,y]; curvature and shear strain stay linear.
%   fint = sum_e int ( Bbar' [N;M] + Bs' Q ) dA          Bbar = [Bm + A(theta) G ; Bk],  theta = G d = [w,x; w,y]
%   KT   = sum_e int ( Bbar' ABD Bbar + Bs' As Bs + G' [Nx Nxy; Nxy Ny] G ) dA
% The last term is the geometric (initial-stress) stiffness of the CURRENT membrane forces. For d = 0 the result equals the
% linear element stiffness of plateElemStiff. act = logical E x 1 (removed elements contribute nothing).
% sec (optional, roadmap X43): T, rp of nonlinear in-plane shear; every element then takes the ABD of the ply secant ratios of its
% current centroid strain (von Karman term included), refreshed at every call; the tangent adds the ratio slopes (nlShearTangent).
% mesh.D0 (optional, roadmap X79): initial imperfection w0, the slopes are those of w + w0 (vkTotal).
E = mesh.E; nd = numel(U); g = 1/sqrt(3); gl = isfield(mesh,'green'); Ue = edofU(U,edof); D0 = imperfDof(mesh,Ue);   % gl: finite membrane strain (X86: glTerms, glAdd)
ABDe = []; if nargin > 6, [r,dr] = secantSlope(sec.T,sec.rp,plateNLStrain(Ue,mesh)); ABDe = secantABD(sec.T,r); end
fe = zeros(E,20); Kall = zeros(20,20,E);
for q = 1:size(mesh.sizes,1)
    idx = find(mesh.sizeId == q); Eq = numel(idx); hx = mesh.sizes(q,1)/2; hy = mesh.sizes(q,2)/2; d = Ue(idx,:); d0 = D0(idx,:);
    A = ABD; if ~isempty(ABDe), A = reshape(ABDe(idx,:).',6,6,Eq); end      % 6 x 6, or one page per element (X43)
    feq = zeros(Eq,20); Keq = zeros(20,20,Eq);
    for xi = [-g g]
        for et = [-g g]
            [Bmb,Bs] = plateB(xi,et,hx,hy); Bm = Bmb(1:3,:); Bk = Bmb(4:6,:);
            [~,Nx,Ny] = shp(xi,et,hx,hy); G1 = zeros(1,20); G2 = zeros(1,20);
            for i = 1:4, G1(5*(i-1)+3) = Nx(i); G2(5*(i-1)+3) = Ny(i); end
            [tx,ty,vk] = vkTotal(d*G1',d*G2',d0,G1,G2);                % w,x and w,y of w + w0 at the Gauss point (Eq x 1)
            [vg,F] = glTerms(d,G1,G2,gl); em = d*Bm' + vk + vg;         % membrane strain (vg = 0 without finite strain)
            s = pageStress([em, d*Bk'],A);                             % [N M] (Eq x 6)
            Q = (d*Bs')*As';                                           % shear resultants (Eq x 2)
            Nxx = s(:,1); Nyy = s(:,2); Nxy = s(:,3); w = hx*hy; [fg,R1,R2,R3,Kgl] = glAdd(F,s);
            feq = feq + w*( s(:,1:3)*Bm + s(:,4:6)*Bk + Q*Bs + (tx.*Nxx + ty.*Nxy)*G1 + (ty.*Nyy + tx.*Nxy)*G2 ) + w*fg;
            Bbar = repmat(Bmb,1,1,Eq);
            Bbar(1,:,:) = Bbar(1,:,:) + permute(tx.*G1,[3 2 1]);
            Bbar(2,:,:) = Bbar(2,:,:) + permute(ty.*G2,[3 2 1]);
            Bbar(3,:,:) = Bbar(3,:,:) + permute(ty.*G1 + tx.*G2,[3 2 1]);
            Bbar(1,:,:) = Bbar(1,:,:) + permute(R1,[3 2 1]); Bbar(2,:,:) = Bbar(2,:,:) + permute(R2,[3 2 1]);   % u, v rows (X86; 0 without)
            Bbar(3,:,:) = Bbar(3,:,:) + permute(R3,[3 2 1]);
            Kp = pagemtimes(Bbar,'transpose',pagemtimes(A,Bbar),'none') + Bs'*As*Bs;
            Kg = reshape((G1'*G1)*1,400,1)*Nxx.' + reshape(G2'*G2,400,1)*Nyy.' + reshape(G1'*G2 + G2'*G1,400,1)*Nxy.';
            Keq = Keq + w*(Kp + reshape(Kg,20,20,Eq)) + w*Kgl;
        end
    end
    if ~isempty(ABDe), [gp,c0] = rectPoints(hx,hy); Keq = Keq + nlShearTangent(d,d0,gp,c0,sec.T,dr(idx,:),gl); end   % consistent tangent of the secant law (X43)
    fe(idx,:) = feq; Kall(:,:,idx) = Keq;
end
fe = fe.*act; Kall = Kall.*reshape(act,1,1,E);
fint = zeros(nd,1);
for i = 1:20, fint = fint + accumarray(edof(:,i),fe(:,i),[nd 1]); end
I = repmat(permute(edof,[2 3 1]),1,20,1); J = repmat(permute(edof,[3 2 1]),20,1,1);
KT = sparse(I(:),J(:),Kall(:),nd,nd);
end
