function o = ptSandwich(c,Rec)
% PTSANDWICH  sandwich failure modes of the plate (elastic estimates, worst element; old GUI ptSandwich).
% Module: gui (private)  |  used by: modelPlateText
o = {}; if ~any(c.R.Me.Ez(c.L.mat) > 0), return; end
pr = 0; if ~isempty(c.P.press), pr = max(abs(c.P.press(:,1))); end
fp = 0; if ~isempty(c.P.pts), fp = max(abs(c.P.pts(:,5))); end
s = plateSandwich(Rec,c.R,c.L,pr,fp,c.p.contact,min(c.P.a,c.P.b));
o{end+1} = 'SANDWICH FAILURE MODES (elastic estimates, worst element; shear factor from the equilibrium shear stress):';
for q = 1:numel(s.name), o{end+1} = sprintf('  %-40s FI = %8.3f at (%.1f, %.1f)  [%s]',s.name{q},s.FI(q),s.x(q),s.y(q),ternary(s.FI(q) >= 1,'FAILED','safe')); end %#ok<AGROW>
for q = 1:numel(s.note), o{end+1} = ['  NOTE: ' s.note{q}]; end %#ok<AGROW>
o{end+1} = '  Ply criteria do not apply to the core; debonding: delamination index at the face/core interface. Set a contact width to check point loads.';
end
