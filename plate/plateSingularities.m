function sg = plateSingularities(P,Res)
% PLATESINGULARITIES  locations where local results depend on the mesh (roadmap A6, accuracy policy item 2).
%   sg = plateSingularities(P,Res)   P = plateSolve input, Res = its result  ->  struct array with the fields
%        type   'cutout corner' | 'circular hole' | 'V-notch root' | 'point load' | 'point support'
%        x, y   location [mm];  r  radius of a circular hole (0 otherwise);  dev  removed area of a hole relative to the exact
%        circle (NaN otherwise);  note  one-line explanation
% 'cutout corner': re-entrant corner of the plate region (3 of the 4 elements around a node are active): the stress there is
% singular, the peak value grows with mesh refinement. Staircase corners around a circular hole are not listed one by one: the
% hole is one entry. Point loads and point supports produce singular local deflections, moments and stresses.
% Module: plate (public)  |  used by: plateAccuracy
sg = struct('type',{},'x',{},'y',{},'r',{},'dev',{},'note',{});
m = Res.mesh; X = Res.X(:); Y = Res.Y(:); nn = numel(X); hmax = max([m.dxv m.dyv]);
act = true(m.E,1); if isfield(Res,'active'), act = logical(Res.active(:)); end
holes = zeros(0,3);
if isfield(P,'cut') && ~isempty(P.cut)
    for k = find(P.cut(:,1) == 2)'
        cx = P.cut(k,2); cy = P.cut(k,3); r = P.cut(k,4);
        inside = ((m.xcE - cx).^2 + (m.ycE - cy).^2 <= r^2) & ~act;       % removed elements that belong to this circle
        aRem = sum(m.dxE(inside).*m.dyE(inside)); dev = (aRem - pi*r^2)/(pi*r^2);
        nAcross = r/max(mean([m.dxE(inside); m.dyE(inside)]),eps);
        sg(end+1) = struct('type','circular hole','x',cx,'y',cy,'r',r,'dev',dev, ...
            'note',sprintf('staircase edge, %.1f elements across the radius, removed area %+.1f %% against the exact circle; stresses at the edge depend on the mesh', ...
            nAcross,100*dev)); %#ok<AGROW>
        holes(end+1,:) = [cx cy r]; %#ok<AGROW>
    end
end
notches = cell(0,1);
if isfield(P,'cut') && ~isempty(P.cut)
    for k = find(P.cut(:,1) == 3)'
        gn = plateNotchOutline(P.a,P.b,P.cut(k,2),P.cut(k,3),P.cut(k,4),P.cut(k,5),P.cut(k,6:end)); notches{end+1} = gn.poly; %#ok<AGROW>
        sg(end+1) = struct('type','V-notch root','x',P.cut(k,2),'y',P.cut(k,3),'r',0,'dev',NaN, ...
            'note',sprintf('staircase flanks (opening %g deg, root radius %g mm): indicative only, the peak grows with refinement; use the mapped mesh with a root radius',P.cut(k,4),P.cut(k,5))); %#ok<AGROW>
    end
end
cnt = accumarray(reshape(m.nodes(act,:),[],1),1,[nn 1]);
for i = find(cnt == 3)'
    inHole = false;
    for k = 1:numel(notches)                                              % staircase corners along the flanks: the notch is one entry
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
if isfield(P,'pts') && ~isempty(P.pts)
    for r = 1:size(P.pts,1)
        if any(abs(P.pts(r,3:7)) > 0)
            sg(end+1) = struct('type','point load','x',P.pts(r,1),'y',P.pts(r,2),'r',0,'dev',NaN, ...
                'note','point load: deflection, moments and stresses under the load are singular'); %#ok<AGROW>
        end
    end
end
if isfield(P,'cons')
    for r = 1:numel(P.cons)
        c = P.cons(r);
        if c.x1 == c.x2 && c.y1 == c.y2 && c.dof(3)
            sg(end+1) = struct('type','point support','x',c.x1,'y',c.y1,'r',0,'dev',NaN, ...
                'note','point support: the reaction and the moments next to it are singular'); %#ok<AGROW>
        end
    end
end
end
