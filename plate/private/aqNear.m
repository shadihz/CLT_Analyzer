function [L,near] = aqNear(L,locs,m,hole,isNotch,clampSeg)
% Module: plate (private)  |  used by: plateAccuracyQ
% per reported maximum (locs rows {name x y}): near = within 3 local element sizes of the hole edge, notch root or a clamped edge
near = false(size(locs,1),1);
for k = 1:size(locs,1)
    x = locs{k,2}; y = locs{k,3}; dmin = max(hypot(x - hole(1),y - hole(2)) - hole(3),0); kind = 'circular hole'; if isNotch, kind = 'V-notch root'; end; if isinf(hole(1)), dmin = Inf; kind = 'flagged location'; end
    for s = 1:size(clampSeg,1)
        sg = clampSeg(s,:); d = sg(3:4) - sg(1:2); tt = max(0,min(1,((x - sg(1))*d(1) + (y - sg(2))*d(2))/max(d*d',eps)));
        dd = hypot(x - (sg(1) + tt*d(1)),y - (sg(2) + tt*d(2))); if dd < dmin, dmin = dd; kind = 'clamped edge'; end
    end
    [~,ie] = min((m.xc - x).^2 + (m.yc - y).^2); hloc = sqrt(m.area(ie));
    if dmin <= 3*hloc
        near(k) = true;
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is NEAR a %s (%.1f mm away): mesh-dependent, do not quote this value.',locs{k,1},x,y,kind,dmin); %#ok<AGROW>
    else
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is away from the flagged locations.',locs{k,1},x,y); %#ok<AGROW>
    end
end
end
