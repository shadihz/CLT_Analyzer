function s = envInfoText(r)
% ENVINFOTEXT  the environment info line of step 2 from the results r (R, L, M): dT, moisture and the lowest matrix-property
% retention of the used materials, or the OFF text (old GUI updateEnvInfo).
% Module: gui (private)  |  used by: modelView
Hr = r.R.H;
if ~Hr.on, s = 'Environment OFF: dry, nominal properties, no thermal/moisture strains.'; return; end
s = sprintf('dT = %+.1f K,  moisture = %.2f %%',Hr.dT,Hr.Mc);
if Hr.degrade
    used = unique(r.L.mat); [fm,im] = min(Hr.factor(used));
    s = [s sprintf(',  lowest matrix-property retention = %.3f (%s)',fm,r.M.name{used(im)})];
end
end
