function o = rpPuck(R,L,M)
% Module: report (private)  |  used by: buildReport
% report block: progressive damage with Puck's action-plane model (puckDamage, roadmap X56); needs the inclination parameters p+, p-
% of every ply material (material table; 0 = none: then only a line that names the first material without them)
o = {'--- DAMAGE UP TO FINAL FAILURE (Puck action-plane model, gradual degradation) ---'};
u = unique(L.mat(:)); ok = false(size(u)); if all(isfield(M,{'pp','pm'})), ok = M.pp(u) > 0 & M.pm(u) > 0; end
if ~all(ok)
    o = [o {sprintf(' Not shown: no inclination parameters (p+, p-) for %s (material table; 0 = none).',M.name{u(find(~ok,1))}), ''}]; return;
end
P = puckDamage(M,L,R.loads,R.H,struct('p',[M.pp(:) M.pm(:)]));
o{end+1} = sprintf(' first inter-fibre failure %9.3f   final failure %9.3f   (factors on the applied load; final: %s)',P.fpf,P.ult,P.cause);
if ~isnan(P.wedge), o{end+1} = sprintf(' wedge effect of an inclined (mode C) fracture from %9.3f: risk of delamination and local buckling',P.wedge); end
sf = find(P.eta(end,:,2) < 1); md = 'ABC';
o{end+1} = ternary(isempty(sf),' No ply is softened before the final failure.',' Softened plies at the last load step: ply, fracture mode, factor on E2 and nu12, factor on G12:');
for k = sf, o{end+1} = sprintf('   L%-2d  %s  %8.3f  %8.3f',k,md(P.mode(k)),P.eta(end,k,1),P.eta(end,k,2)); end %#ok<AGROW>
o = [o {[' Mode A: cracks open (E2, nu12, G12 lowered); B, C: cracks closed (G12 only). Final failure: first fibre failure, 20 % ply shear ' ...
    'strain, or the wedge effect (a warning, not a measured failure load). Unidirectional strengths; an estimate (validation AK20-AK27).'], ''}];
end
