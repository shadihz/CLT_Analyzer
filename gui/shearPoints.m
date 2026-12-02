function dt = shearPoints(unit,data)
% SHEARPOINTS  pasted shear curve of the Fit shear law dialog: gamma tau, or sx ex ey of a +-45 test; strains in % are converted.
%   dt = shearPoints(unit,data)   unit '-' or '%'; data text (char or cell), one point per line. dt: n x 2 or n x 3.
% Module: gui (public)  |  used by: CLT_Laminate_Analyzer (fitShearGui), libShearFit
ln = strtrim(splitlines(strjoin(cellstr(data),newline))); ln = ln(~cellfun(@isempty,ln));
dt = cellfun(@(x) str2double(regexp(x,'[-+]?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?','match')),ln,'UniformOutput',false);
nc = cellfun(@numel,dt); if isempty(nc) || any(nc ~= nc(1)) || ~ismember(nc(1),[2 3]), error('Each line needs the same 2 (gamma tau) or 3 (sx ex ey) numbers.'); end
dt = vertcat(dt{:}); if strcmp(strtrim(unit),'%'), if nc(1) == 2, dt(:,1) = dt(:,1)/100; else, dt(:,2:3) = dt(:,2:3)/100; end, end
end
