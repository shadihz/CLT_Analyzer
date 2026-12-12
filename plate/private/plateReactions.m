function rea = plateReactions(Rf,U,nc,fixed,owner,mpc)
% Module: plate (private)  |  used by: plateSolve
% reactions per constraint [Rx Ry Rz Mbx Mby]: residual Rf at the fixed DOF it owns plus its multi-point penalty forces; a rigid
% rail row (X98) gets the residual summed over its nodes (the force on its pin)
rea = zeros(nc,5);
for k = find(fixed)'
    if owner(k) == 0, continue; end
    d = mod(k-1,5)+1; rea(owner(k),d) = rea(owner(k),d) + Rf(k);
end
for q = 1:numel(mpc.act)
    m = mpc.act(q); if mpc.d(m) == 0 || any(mpc.own(m) == mpc.railC), continue; end   % rigid rail (X98): below
    viol = mpc.w{m}'*U(mpc.dofs{m});
    if isfield(mpc,'val'), viol = viol - mpc.val(m); end   % prescribed value (X96)
    rea(mpc.own(m),mpc.d(m)) = rea(mpc.own(m),mpc.d(m)) - mpc.al(m)*viol;
end
for r = 1:numel(mpc.railC)                                % rail pin force = residual on the rail nodes (no penalty round-off)
    k = mpc.railK{r}; rea(mpc.railC(r),1:2) = [sum(Rf(5*(k - 1) + 1)) sum(Rf(5*(k - 1) + 2))];
end
end
