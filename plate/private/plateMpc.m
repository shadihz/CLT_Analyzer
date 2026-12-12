function [Kf,mpc] = plateMpc(mpc,fixed,dK,map,Kf)
% Module: plate (private)  |  used by: plateSolve
% penalty stiffness of the multi-point constraints on the free DOF (weight 1e8 x mean diagonal); mpc gains act (constraints that
% act) and al (penalty per constraint), its dofs and w keep only the free DOF
nf = size(Kf,1); I = []; J = []; V = []; act = zeros(0,1); mAl = zeros(1,numel(mpc.dofs));
for m = 1:numel(mpc.dofs)
    dm0 = mpc.dofs{m}(:); w0 = mpc.w{m}(:);
    keep = ~fixed(dm0) & abs(w0) > 1e-12;   % signed weights: rigid rail rows (X98)
    dm = dm0(keep); wm = w0(keep);
    if isempty(dm), continue; end
    al = 1e8*mean(dK(dm)); ii = map(dm);
    [Ii,Jj] = ndgrid(ii,ii); kk = al*(wm*wm');
    I = [I; Ii(:)]; J = [J; Jj(:)]; V = [V; kk(:)]; %#ok<AGROW>
    act(end+1,1) = m; %#ok<AGROW>
    mpc.dofs{m} = dm; mpc.w{m} = wm; mAl(m) = al;
end
if ~isempty(I), Kf = Kf + sparse(I,J,V,nf,nf); end
mpc.act = act; mpc.al = mAl;
end
