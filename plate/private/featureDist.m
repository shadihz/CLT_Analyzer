function d = featureDist(P,X,Y)
% Module: plate (private)  |  used by: plateScenarioQ
% distance of the points (X, Y) to the nearest grading feature on the free outline (X65: radial, not along the lines through the
% feature): point loads, point supports holding w, fixed or clamped edges (any direction), rectangle cutout outlines, circle edges,
% V-notch roots
[sc,d] = cutFeatures(P,X,Y,inf(size(X))); seg = [consFeatures(P); sc];
for k = 1:size(seg,1)
    ab = seg(k,3:4) - seg(k,1:2); t = 0; if any(ab), t = min(max(((X - seg(k,1))*ab(1) + (Y - seg(k,2))*ab(2))/(ab*ab'),0),1); end
    d = min(d,hypot(X - seg(k,1) - t*ab(1),Y - seg(k,2) - t*ab(2)));
end
end
