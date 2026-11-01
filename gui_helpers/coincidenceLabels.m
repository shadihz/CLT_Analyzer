function lbl = coincidenceLabels(rad,names)
% Module: gui_helpers (public)  |  used by: <GUI>
% rad: one row per criterion (radius of the failure envelope vs. load direction).
% Flags criteria whose envelopes agree (within 0.5 %) over a large part of the load directions,
% because such curves overlap and only the last one drawn would be visible.
n = size(rad,1); lbl = names;
for i = 1:n
    same = {};
    for j = 1:n
        if j == i, continue; end
        ok = isfinite(rad(i,:)) & isfinite(rad(j,:));
        if ~any(ok), continue; end
        agree = abs(rad(i,ok) - rad(j,ok)) <= 5e-3*max(rad(i,ok),eps);
        fr = 100*mean(agree);
        if fr >= 99.9
            same{end+1} = [names{j} ' (identical)']; %#ok<AGROW>
        elseif fr >= 40
            same{end+1} = sprintf('%s (%.0f%% of directions)',names{j},fr); %#ok<AGROW>
        end
    end
    if ~isempty(same), lbl{i} = [names{i} '  = ' strjoin(same,', ')]; end
end
end
