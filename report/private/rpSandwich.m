function o = rpSandwich(R,L)
% Module: report (private)  |  used by: buildReport
% report block: sandwich failure modes (membrane and bending loads only, elastic estimates); empty without a core
o = {};
sfr = failSandwich(R,L,transpose(R.sigG(:,1)),transpose(R.sigG(:,2)),0,0,transpose(R.sigG(:,3)));
if ~sfr.on, return; end
o{end+1} = '--- SANDWICH FAILURE MODES (membrane and bending loads only, elastic estimates) ---';
o{end+1} = sprintf(' Core thickness %.3f mm, distance between face centres %.3f mm.',sfr.tc,sfr.d);
for q = 1:numel(sfr.name), o{end+1} = sprintf(' %-40s FI = %8.3f   [%s]',sfr.name{q},sfr.FI(q),ternary(sfr.FI(q) >= 1,'FAILED','safe')); end %#ok<AGROW>
o{end+1} = ' Core shear and crushing need transverse load: see the plate analysis. Ply criteria above do not apply to the core.';
for q = 1:numel(sfr.note), o{end+1} = [' NOTE: ' sfr.note{q}]; end %#ok<AGROW>
o{end+1} = '';
end
