function fd = ncampRowField(s,inMod)
% Module: materials (private)  |  used by: ncampValues
% field of a statistics-table row by its label ('' = row not used)
fd = ''; lb = regexp(s,'^\s*(\S.*?)(?=\s{2,}|$)','tokens','once'); if isempty(lb), return; end
switch lower(strrep(lb{1},' ',''))
    case 'mean', fd = 'mean';
    case 'stdev', fd = 'sd';
    case 'no.spec.', fd = 'n';
    case {'b-basisvalue','b-estimate'}, if ~inMod, fd = 'B'; end
end
end
