function o = ptReactions(Res)
% PTREACTIONS  support reactions, load and reaction sums (with the weight, X105), spring forces, equilibrium error, solver warnings
% (old GUI ptReactions).
% Module: gui (private)  |  used by: modelPlateText
o = {'Support reactions (force exerted by the support on the plate):','  row   Rx[N]        Ry[N]        Rz[N]        Mbx[N.mm]    Mby[N.mm]'};
for q = 1:numel(Res.consRow), o{end+1} = sprintf('  C%-2d %12.4g %12.4g %12.4g %12.4g %12.4g',Res.consRow(q),Res.react(q,:)); end %#ok<AGROW>
o{end+1} = sprintf('Sum of loads    Fx,Fy,Fz = %.4g, %.4g, %.4g N',Res.sumLoad);
if isfield(Res,'weight'), w = Res.weight; o{end+1} = sprintf('  of which weight Fx,Fy,Fz = %.4g, %.4g, %.4g N: mass %.4g kg (plate and masses), centre of mass (%.4g, %.4g) mm',w.force,w.mass,w.centre); end   % X105
o{end+1} = sprintf('Sum of reactions Rx,Ry,Rz = %.4g, %.4g, %.4g N',Res.sumReact);
sp = Res.springF; sc = max(norm(Res.sumLoad),1e-12);
if norm(sp) > 0, o{end+1} = sprintf('Weak stabilisation springs carry Fx,Fy = %.3g, %.3g N (should be ~0)',sp); end
o{end+1} = sprintf('Equilibrium error (all force components) = %.2e %% of the load',100*norm(Res.sumLoad + Res.sumReact + [sp 0])/sc);
for q = 1:numel(Res.warn), o{end+1} = ['WARNING: ' Res.warn{q}]; end %#ok<AGROW>
end
