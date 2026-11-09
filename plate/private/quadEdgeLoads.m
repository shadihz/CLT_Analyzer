function F = quadEdgeLoads(F,PQ,m,tol)
% Module: plate (private)  |  used by: plateQuadAssemble
% edge line loads PQ.lines (rows [edge s1 s2 qx qy qz], roadmap B8) on the boundary mesh edges of the side (of the rectangle or of
% PQ.corners), linear shape functions as in plateSolve
if isfield(PQ,'corners') && ~isempty(PQ.corners), C = PQ.corners; else, C = [0 0; m.a 0; m.a m.b; 0 m.b]; end
sd = [C(1,:) C(4,:); C(2,:) C(3,:); C(1,:) C(2,:); C(4,:) C(3,:)];          % sides 1 left, 2 right, 3 bottom, 4 top
eg = sort([m.quads(:,[1 2]); m.quads(:,[2 3]); m.quads(:,[3 4]); m.quads(:,[4 1])],2);
[eu,~,ic] = unique(eg,'rows'); bd = eu(accumarray(ic,1) == 1,:);              % boundary edges: in one element only
for r = 1:size(PQ.lines,1)
    ln = PQ.lines(r,:); p0 = sd(ln(1),1:2); v = sd(ln(1),3:4) - p0; Ls = norm(v); tv = v/Ls;
    lo = min(ln(2:3)); hi = max(ln(2:3)); if lo == 0 && hi == 0, hi = Ls; end
    s = (m.X - p0)*tv'; dn = abs((m.X - p0)*[-tv(2); tv(1)]);
    for k = find(all(dn(bd) < tol,2))'                                         % mesh edges on this side
        i1 = bd(k,1); i2 = bd(k,2); if s(i2) < s(i1), [i1,i2] = deal(i2,i1); end
        t1 = s(i1); t2 = s(i2); p_ = max(lo,t1); q_ = min(hi,t2);
        if q_ <= p_, continue; end
        Lk = t2 - t1; I1 = ((t2 - p_)^2 - (t2 - q_)^2)/(2*Lk); I2 = ((q_ - t1)^2 - (p_ - t1)^2)/(2*Lk);   % linear shape functions, as in plateSolve
        F(5*(i1-1) + (1:3)) = F(5*(i1-1) + (1:3)) + I1*ln(4:6)';
        F(5*(i2-1) + (1:3)) = F(5*(i2-1) + (1:3)) + I2*ln(4:6)';
    end
end
end
