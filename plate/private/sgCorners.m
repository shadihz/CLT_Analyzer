function sg = sgCorners(m,act,X,Y,holes,notches)
% Module: plate (private)  |  used by: plateSingularities
% re-entrant corners (3 of the 4 elements around a node active); staircase corners along a hole or notch flank are not listed (the
% hole or notch is one entry)
sg = sgEmpty(); hmax = max([m.dxv m.dyv]);
cnt = accumarray(reshape(m.nodes(act,:),[],1),1,[numel(X) 1]);
for i = find(cnt == 3)'
    inHole = false;
    for k = 1:numel(notches)
        pl = notches{k}; ds = arrayfun(@(q) ptSegDist([X(i) Y(i)],[pl(q,:) pl(q+1,:)]),1:size(pl,1)-1);
        if min(ds) <= 2*hmax, inHole = true; end
    end
    for k = 1:size(holes,1)
        if hypot(X(i) - holes(k,1),Y(i) - holes(k,2)) <= holes(k,3) + 2*hmax, inHole = true; break; end
    end
    if ~inHole
        sg(end+1) = struct('type','cutout corner','x',X(i),'y',Y(i),'r',0,'dev',NaN, ...
            'note','re-entrant corner: the stress is singular, the peak value grows with mesh refinement'); %#ok<AGROW>
    end
end
end
