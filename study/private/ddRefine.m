function best = ddRefine(M,mat,best,loads,F,opt)
% Module: study (private)  |  used by: ddSearch
% continuous Phi, Psi from the grid optimum best: two nested local grids (step/10, step/100) over +-one coarser step around the
% current best, clipped to 0..90 deg with Phi <= Psi (a simplex start on the Phi = 0 edge does not move, X33 EH4)
o = opt; o.refine = false; s = opt.step;
for pass = 1:2
    d = -s:s/10:s; [p,q] = meshgrid(min(max(best.ang(1) + d,0),90),min(max(best.ang(2) + d,0),90));
    for k = find(p(:) <= q(:))'
        r = ddPoint(M,mat,[p(k) q(k)],[],loads,F,o);
        if r(3) > best.R, best = struct('ang',r(1:2),'R',r(3)); end
    end
    s = s/10;
end
end
