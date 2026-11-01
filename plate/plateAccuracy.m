function acc = plateAccuracy(P,Res,h,lin,cv,locs)
% PLATEACCURACY  accuracy report of a static plate result: model-form limits, discretisation error, singular locations (roadmap A6).
%   acc = plateAccuracy(P,Res,h,lin,cv,locs)
%     P     plateSolve input;  Res  its result;  h  laminate thickness [mm];  lin  plateLinearityCheck output
%     cv    plateConvergence output for THIS model, or [] when no study was run
%     locs  cell array {label,x,y; ...} of result maxima to test against the singular locations (may be empty)
%   acc.lines   report text (cell array of char);  acc.sing  singular locations (plateSingularities)
%   acc.near    logical per row of locs: the maximum lies within 3 element sizes of a singular location
%   acc.thickRatio  h / shorter plate side
% The text separates what the mesh study can say (discretisation error) from what it cannot (model form: linear theory,
% first-order shear theory, first-ply failure) and flags locations whose local values must not be quoted.
% Module: plate (public)  |  used by: <GUI>
if nargin < 6, locs = cell(0,3); end
m = Res.mesh; sg = plateSingularities(P,Res); sl = 0; acc.thickRatio = h/min(P.a,P.b);
if isfield(Res,'nl'), sl = max([max(abs(diff(Res.w,1,1)./diff(Res.X,1,1)),[],'all'), max(abs(diff(Res.w,1,2)./diff(Res.Y,1,2)),[],'all')]); end
L = accuracyModelForm(Res,P,h,lin,sl);
L{end+1} = 'Discretisation:';
ar = max(max(m.dxv)/min(m.dyv),max(m.dyv)/min(m.dxv));
L{end+1} = sprintf('  - mesh %d x %d, element size x %.3g..%.3g mm, y %.3g..%.3g mm, max aspect ratio %.1f.', ...
    m.nx,m.ny,min(m.dxv),max(m.dxv),min(m.dyv),max(m.dyv),ar);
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
            L{end+1} = sprintf('  - %s: values oscillate between the study meshes, spread %.2g %%, target %.0f %% -> %s.', ...
                cv.name{q},100*e.bound,100*cv.target(q),v); %#ok<AGROW>
        else
            L{end+1} = sprintf('  - %s: NOT converged (%s): do not quote it.',cv.name{q},e.status); %#ok<AGROW>
        end
    end
end
L{end+1} = 'Singular or mesh-dependent locations (local values there must not be quoted):';
if isempty(sg)
    L{end+1} = '  - none found (no re-entrant corners, point loads, point supports or circular holes).';
else
    for i = 1:min(numel(sg),12)
        L{end+1} = sprintf('  - %s at (%.1f, %.1f): %s.',sg(i).type,sg(i).x,sg(i).y,sg(i).note); %#ok<AGROW>
    end
    if numel(sg) > 12, L{end+1} = sprintf('  - ... and %d more.',numel(sg) - 12); end
end
clampSeg = zeros(0,4);                                   % clamped / fixed edges: stress boundary layer, mesh-dependent peaks
if isfield(P,'cons')
    for r = 1:numel(P.cons)
        c = P.cons(r);
        if c.dof(3) && c.dof(4) && c.dof(5) && hypot(c.x2 - c.x1,c.y2 - c.y1) > 0, clampSeg(end+1,:) = [c.x1 c.y1 c.x2 c.y2]; end %#ok<AGROW>
    end
end
if ~isempty(clampSeg)
    L{end+1} = '  - clamped / fixed edges: the bending moment and the ply stresses change steeply in a thin layer next to the edge; the peak value at element centroids keeps growing when the mesh is refined toward the edge (grade the mesh there, or run the convergence study).';
end
segDist = @(x,y,s) hypot(x - (s(1) + max(0,min(1,((x-s(1))*(s(3)-s(1)) + (y-s(2))*(s(4)-s(2)))/max((s(3)-s(1))^2 + (s(4)-s(2))^2,eps)))*(s(3)-s(1))), ...
                        y - (s(2) + max(0,min(1,((x-s(1))*(s(3)-s(1)) + (y-s(2))*(s(4)-s(2)))/max((s(3)-s(1))^2 + (s(4)-s(2))^2,eps)))*(s(4)-s(2))));
acc.near = false(size(locs,1),1);
for k = 1:size(locs,1)
    x = locs{k,2}; y = locs{k,3}; dmin = Inf; kind = '';
    for i = 1:numel(sg)
        d = hypot(x - sg(i).x,y - sg(i).y); if strcmp(sg(i).type,'circular hole'), d = max(d - sg(i).r,0); end
        if d < dmin, dmin = d; kind = sg(i).type; end
    end
    for s = 1:size(clampSeg,1)
        d = segDist(x,y,clampSeg(s,:)); if d < dmin, dmin = d; kind = 'clamped edge'; end
    end
    [ix,iy,~,~] = plateLocate(m,min(max(x,0),m.a),min(max(y,0),m.b)); hloc = max(m.dxv(ix),m.dyv(iy));
    if dmin <= 3*hloc
        acc.near(k) = true;
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is NEAR a %s (%.1f mm away): mesh-dependent, do not quote this value.',locs{k,1},x,y,kind,dmin); %#ok<AGROW>
    else
        L{end+1} = sprintf('  - %s at (%.1f, %.1f) is away from the flagged locations.',locs{k,1},x,y); %#ok<AGROW>
    end
end
acc.lines = L; acc.sing = sg;
end
