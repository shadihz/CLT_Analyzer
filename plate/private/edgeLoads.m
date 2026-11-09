function F = edgeLoads(F,lines,g)
% Module: plate (private)  |  used by: plateLoads
% edge line loads [edge s1 s2 qx qy qz], force per length (edge 1 L, 2 R, 3 B, 4 T; s1 = s2 = 0 is the whole edge), linear shape functions
for r = 1:size(lines,1)
    ln = lines(r,:);
    ed = ln(1); lo = min(ln(2),ln(3)); hi = max(ln(2),ln(3));
    if ed <= 2, tn = g.ys; Lt_ = g.b; else, tn = g.xs; Lt_ = g.a; end
    if lo == 0 && hi == 0, hi = Lt_; end
    for k = 1:numel(tn)-1
        t1 = tn(k); t2 = tn(k+1); p_ = max(lo,t1); q_ = min(hi,t2);
        if q_ <= p_, continue; end
        [e_,i1,i2] = edgeSegment(ed,k,g.nx,g.ny);
        if ~g.active(e_), continue; end                          % edge belongs to a cutout
        Lk = t2 - t1;
        I1 = ((t2-p_)^2 - (t2-q_)^2)/(2*Lk); I2 = ((q_-t1)^2 - (p_-t1)^2)/(2*Lk);
        F(5*(i1-1)+(1:3)) = F(5*(i1-1)+(1:3)) + I1*ln(4:6)';
        F(5*(i2-1)+(1:3)) = F(5*(i2-1)+(1:3)) + I2*ln(4:6)';
    end
end
end
