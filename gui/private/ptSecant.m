function o = ptSecant(Res)
% PTSECANT  nonlinear in-plane shear (option 7): load steps, passes, smallest secant ratio and where (old GUI ptSecant).
% Module: gui (private)  |  used by: modelPlateText
o = {}; if ~isfield(Res,'secant'), return; end
sc = Res.secant; r = sc.ratio; r(~Res.active(:),:) = NaN; [rm,ix] = min(r(:)); [ie,kp] = ind2sub(size(r),ix);
mE = Res.mesh; if ~isfield(mE,'xcE'), mE.xcE = mE.xc; mE.ycE = mE.yc; end   % general meshes keep the element centres in xc, yc (X44)
o{end+1} = sprintf(['NONLINEAR IN-PLANE SHEAR (option 7, Ramberg-Osgood, secant moduli per element and ply): %d load steps, at most %d %s per step%s; ' ...
    'smallest secant ratio G12s/G12 = %.3f (layer %d, element %d at x = %.1f, y = %.1f). Proportional loading assumed; natural frequencies and buckling use the initial stiffness.'], ...
    numel(sc.iter),max(sc.iter),ternary(isfield(Res,'nl'),'Newton iterations (with large deflection)','passes'),ternary(sc.converged,'',' (NOT converged at every step)'),rm,kp,ie,mE.xcE(ie),mE.ycE(ie));
end
