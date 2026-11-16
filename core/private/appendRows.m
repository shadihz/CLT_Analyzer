function Me = appendRows(Me,idx)
% Module: core (private)  |  used by: inSituEnv
% material set Me with copies of its rows idx appended (every numeric or cell field with one entry per material row)
nm = numel(Me.E1);
for f = fieldnames(Me)'
    v = Me.(f{1}); if (isnumeric(v) || iscell(v)) && numel(v) == nm, Me.(f{1}) = [v(:); v(idx(:))]; end
end
end
