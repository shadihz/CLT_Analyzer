function [sg,holes] = sgHoles(P,m,act)
% Module: plate (private)  |  used by: plateSingularities
% circular holes (cut rows of type 2): staircase edge, elements across the radius, removed area against the exact circle;
% holes rows [xc yc r]
sg = sgEmpty(); holes = zeros(0,3);
if ~isfield(P,'cut') || isempty(P.cut), return; end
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
