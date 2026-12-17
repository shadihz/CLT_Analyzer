function [F,mpc] = mpcPrescribed(F,mpc,cons)
% Module: plate (private)  |  used by: plateSolve, gridSecantPass
% prescribed value (roadmap X96) of each acting multi-point constraint (a support point between nodes): the penalty al (w'u - val)
% adds the load al val w on its free DOF; mpc.val (0 without a prescribed displacement) for plateReactions
mpc.val = zeros(1,numel(mpc.dofs));
if ~isfield(cons,'disp'), return; end
for m = mpc.act(:)'
    v = cons(mpc.own(m)).disp;
    if isempty(v) || mpc.d(m) == 0, continue; end   % d = 0: internal rigid-rail row (X98), no value
    mpc.val(m) = v(mpc.d(m)); F(mpc.dofs{m}) = F(mpc.dofs{m}) + mpc.al(m)*mpc.val(m)*mpc.w{m};
end
end
