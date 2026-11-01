function acc = plateAccuracyQ(P,Res,h,lin,cv,locs)
% PLATEACCURACYQ  accuracy report of a static result on the mapped hole mesh (roadmap B3, accuracy policy).
%   acc = plateAccuracyQ(P,Res,h,lin,cv,locs)  arguments as plateAccuracy; cv = plateHoleConvergence output for THIS model or [].
%   acc.lines text (cell array), acc.near logical per row of locs (the maximum lies within 3 local element sizes of the hole edge or a
%   clamped edge). Model-form lines are the same as in plateAccuracy.
% Module: plate (public)  |  used by: <GUI>
if nargin < 6, locs = cell(0,3); end
m = Res.mesh; hole = Res.hole; if isempty(hole), hole = [Inf Inf 0]; end   % empty = quadrilateral outline without a hole
isNotch = isfield(Res,'notch'); if isNotch, hole = [Res.notch(1:2) 0]; end         % V-notch: distances are measured from the root point
sl = 0; if isfield(Res,'nl'), we = mean(Res.w(m.quads),2); sl = max(hypot(m.Gq.x*we,m.Gq.y*we)); end
L = accuracyModelForm(Res,P,h,lin,sl);
L{end+1} = 'Discretisation:';
ar = zeros(m.E,1);
for e = 1:m.E
    xy = m.X(m.quads(e,:),:); s = sqrt(sum((xy([2 3 4 1],:) - xy).^2,2)); ar(e) = max(s)/min(s);
end
mshTxt = 'mapped mesh (hole follows the exact circle)'; if isinf(hole(1)), mshTxt = 'quadrilateral mesh (straight edges, exact outline)'; elseif isNotch, mshTxt = 'mapped mesh (notch flanks and root follow the exact shape)'; end
L{end+1} = sprintf(['  - ' mshTxt ': %d elements, %d nodes, element size %.3g..%.3g mm (square root of area), max aspect ratio %.1f, minimum angle %.1f deg, maximum angle %.1f deg.'], ...
    m.E,m.nn,sqrt(min(m.area)),sqrt(max(m.area)),max(ar),m.minAngle,m.maxAngle);
if m.minAngle < 20, L{end+1} = '  - WARNING: elements with a minimum angle below 20 degrees (hole close to an edge or strongly skewed corner): refine or reshape; accuracy is reduced there.'; end
if isempty(cv)
    L{end+1} = '  - error estimate not available: press "Convergence study" on the Analysis tab (targets: global quantities 2 %, local stresses 5 %).';
else
    for q = 1:size(cv.val,1)
        e = cv.est(q);
        if e.ok
            ec = abs(cv.val(q,1) - e.fext)/abs(e.fext);
            if ec <= cv.target(q), v = 'within the target'; else, v = 'ABOVE the target, refine the mesh'; end
            L{end+1} = sprintf('  - %s: the current mesh deviates about %.2g %% from the extrapolated value (finest study mesh %.2g %%, observed order %.2f), target %.0f %% -> %s.', ...
                cv.name{q},100*ec,100*e.err,e.p,100*cv.target(q),v); %#ok<AGROW>
        elseif strcmp(e.status,'oscillating')
            if e.bound <= cv.target(q), v = 'within the target'; else, v = 'ABOVE the target'; end
            L{end+1} = sprintf('  - %s: values oscillate between the study meshes, spread %.2g %%, target %.0f %% -> %s.',cv.name{q},100*e.bound,100*cv.target(q),v); %#ok<AGROW>
        else
            L{end+1} = sprintf('  - %s: NOT converged (%s): do not quote it.',cv.name{q},e.status); %#ok<AGROW>
        end
    end
end
L{end+1} = 'Singular or mesh-dependent locations (local values there must not be quoted):';
if isNotch, L{end+1} = sprintf('  - V-notch root at (%.1f, %.1f), opening %g deg, root radius %g mm: the peak depends on the radius and tends to infinity for a sharp tip. Quote the edge value only with a converged study; never quote a centroid peak.',Res.notch); elseif ~isinf(hole(1)), L{end+1} = sprintf('  - circular hole at (%.1f, %.1f), radius %.1f: exact geometry, no staircase; the stress concentration at the edge is resolved only if enough elements surround the hole (see the convergence study).',hole(1),hole(2),hole(3)); else, L{end+1} = '  - acute corners of the outline (below about 60 degrees) are stress singularities for simple supports and clamps: values next to them are mesh dependent.'; end
if isfield(P,'pts') && ~isempty(P.pts)
    for r = 1:size(P.pts,1)
        if any(abs(P.pts(r,3:7)) > 0), L{end+1} = sprintf('  - point load at (%.1f, %.1f): deflection, moments and stresses under the load are singular.',P.pts(r,1),P.pts(r,2)); end %#ok<AGROW>
    end
end
clampSeg = zeros(0,4);
if isfield(P,'cons')
    for r = 1:numel(P.cons)
        c = P.cons(r);
        if c.dof(3) && c.dof(4) && c.dof(5) && hypot(c.x2 - c.x1,c.y2 - c.y1) > 0, clampSeg(end+1,:) = [c.x1 c.y1 c.x2 c.y2]; end %#ok<AGROW>
        if c.x1 == c.x2 && c.y1 == c.y2 && c.dof(3), L{end+1} = sprintf('  - point support at (%.1f, %.1f): the reaction and the moments next to it are singular.',c.x1,c.y1); end %#ok<AGROW>
    end
end
if ~isempty(clampSeg), L{end+1} = '  - clamped / fixed edges: the bending moment and the ply stresses change steeply in a thin layer next to the edge; the peak at element centroids keeps growing with refinement there.'; end
acc.near = false(size(locs,1),1);
for k = 1:size(locs,1)
    x = locs{k,2}; y = locs{k,3}; dmin = max(hypot(x - hole(1),y - hole(2)) - hole(3),0); kind = 'circular hole'; if isNotch, kind = 'V-notch root'; end; if isinf(hole(1)), dmin = Inf; kind = 'flagged location'; end
    for s = 1:size(clampSeg,1)
        sg = clampSeg(s,:); d = sg(3:4) - sg(1:2); tt = max(0,min(1,((x - sg(1))*d(1) + (y - sg(2))*d(2))/max(d*d',eps)));
        dd = hypot(x - (sg(1) + tt*d(1)),y - (sg(2) + tt*d(2))); if dd < dmin, dmin = dd; kind = 'clamped edge'; end
    end
    [~,ie] = min((m.xc - x).^2 + (m.yc - y).^2); hloc = sqrt(m.area(ie));
    if dmin <= 3*hloc
        acc.near(k) = true;
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is NEAR a %s (%.1f mm away): mesh-dependent, do not quote this value.',locs{k,1},x,y,kind,dmin); %#ok<AGROW>
    else
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is away from the flagged locations.',locs{k,1},x,y); %#ok<AGROW>
    end
end
acc.lines = L; acc.sing = [];
end
