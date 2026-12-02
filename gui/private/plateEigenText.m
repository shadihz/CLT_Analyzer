function o = plateEigenText(m,pr)
% PLATEEIGENTEXT  report lines of natural frequencies or buckling (old GUI showEigenText).
% Module: gui (private)  |  used by: modelPlateText
Eg = pr.eig; p = m.plate; o = {};
ms = sprintf('mesh %d x %d',round(p.nx),round(p.ny)); if ~isempty(Eg.F), ms = sprintf('general mesh, %d elements',size(Eg.F,1)); end
if strcmp(Eg.kind,'modal')
    o{end+1} = sprintf('NATURAL FREQUENCIES (plate %g x %g mm, %s, %.2f s)',p.a,p.b,ms,pr.tt);
    o{end+1} = '  mode   f [Hz]      omega [rad/s]   type';
    for q = 1:numel(Eg.val)
        tp = strtok(Eg.titles{q}(strfind(Eg.titles{q},'(')+1:end),')');
        o{end+1} = sprintf('  %3d  %10.3f  %12.2f    %s',q,Eg.val(q),2*pi*Eg.val(q),tp); %#ok<AGROW>
    end
    if Eg.nrigid > 0, o{end+1} = sprintf('  (%d rigid-body mode(s) with f < 0.01 Hz were removed: model is partly free)',Eg.nrigid); end
    o = [o {'  Mode shapes: choose "Eigen mode shape" in the Show list; pick the mode in the Mode list.','  Mass includes rotary inertia; hygrothermal loading and prestress are not included.'}];
else
    o{end+1} = sprintf('BUCKLING (linear eigenvalue, reference = applied plate loads, %s, %.2f s)',ms,pr.tt);
    o{end+1} = sprintf('  reference prestress extremes: Nx min = %.4g, Ny min = %.4g N/mm, |Nxy| max = %.4g N/mm',Eg.ref(1),Eg.ref(2),Eg.ref(3));
    o{end+1} = '  mode   load factor (critical load = factor x reference load)';
    for q = 1:numel(Eg.val), o{end+1} = sprintf('  %3d   %12.5g',q,Eg.val(q)); end %#ok<AGROW>
    o = [o {'  A factor < 1 means the reference load already exceeds the critical load.','  Thermal/moisture prestress (if enabled) is scaled together with the mechanical loads.'}];
end
if ~isempty(shearLaws(m,m.res.M)), o{end+1} = '  Option 7 (nonlinear in-plane shear) does not apply here: the initial (linear) stiffness is used.'; end
end
