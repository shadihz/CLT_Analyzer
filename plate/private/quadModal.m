function Res = quadModal(PQ,m,T,free,Kf,nk)
% Module: plate (private)  |  used by: plateEigQ
% free vibration on a general mesh: the lowest nk natural frequencies above the rigid-mode limit of modalKeep (shifted eigenproblem, as plateModal), mode
% vectors U (all DOF, global axes), normalised shapes W per node (w for a bending mode, |u,v| for an in-plane mode), rigid-body count
M = quadMass(PQ,m); Mp = T'*M*T; Mf = Mp(free,free); Mf = (Mf + Mf')/2;
[V,d] = eigPairs(Kf + Mf,Mf,nk + 8,'smallest'); fq = sqrt(max(d - 1,0))/(2*pi);
keep = modalKeep(fq); nrig = numel(fq) - numel(keep); keep = keep(1:min(nk,numel(keep)));
Phi = zeros(size(T,1),numel(keep)); Phi(free,:) = V(:,keep); U = T*Phi;
W = U(3:5:end,:); ip = hypot(U(1:5:end,:),U(2:5:end,:)); bend = vecnorm(W,2,1) >= vecnorm(ip,2,1);
W(:,~bend) = ip(:,~bend); W = W./max(abs(W),[],1); typ = repmat({'bending'},1,numel(keep)); typ(~bend) = {'in-plane'};
Res = struct('mesh',m,'X',m.X(:,1),'Y',m.X(:,2),'a',m.a,'b',m.b,'nd',size(T,1),'quad',true, ...
    'modal',struct('f',fq(keep),'W',W,'U',U,'type',{typ},'nrigid',nrig));
end
