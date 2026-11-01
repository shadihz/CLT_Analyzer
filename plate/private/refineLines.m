function t = refineLines(t0,m)
% Module: plate (private)  |  used by: plateConvergence
% subdivide every interval of the node lines t0 into m equal parts (nested mesh refinement; keeps a graded spacing)
n = numel(t0); t = interp1(0:n-1,t0,linspace(0,n-1,(n-1)*m+1));
end
