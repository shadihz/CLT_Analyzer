function [sg,notches] = sgNotches(P)
% Module: plate (private)  |  used by: plateSingularities
% V-notch roots (cut rows of type 3, staircase flanks) and their outlines notches (cell of polygons)
sg = sgEmpty(); notches = cell(0,1);
if ~isfield(P,'cut') || isempty(P.cut), return; end
for k = find(P.cut(:,1) == 3)'
    gn = plateNotchOutline(P.a,P.b,P.cut(k,2),P.cut(k,3),P.cut(k,4),P.cut(k,5),P.cut(k,6:end)); notches{end+1} = gn.poly; %#ok<AGROW>
    sg(end+1) = struct('type','V-notch root','x',P.cut(k,2),'y',P.cut(k,3),'r',0,'dev',NaN, ...
        'note',sprintf('staircase flanks (opening %g deg, root radius %g mm): indicative only, the peak grows with refinement; use the mapped mesh with a root radius',P.cut(k,4),P.cut(k,5))); %#ok<AGROW>
end
end
