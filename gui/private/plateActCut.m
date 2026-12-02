function dcu = plateActCut(p,act,k,sel)
% PLATEACTCUT  cutout table after a cutout button: add a rectangle or a circular hole, delete the selected rows, or cutout preset k
% (1 L-shaped plate, 2 central opening, 3 central circular hole, 4 notch at the left edge, 5 V-notch at the left edge; old GUI
% addCutout, cutPreset, delRows).
% Module: gui (private)  |  used by: plateAction
T = plateTypes(); dcu = p.cutouts; A = p.a; B = p.b; s = T.cutShapes;
switch act
    case 'addRect', dcu(end+1,:) = {true,s{1},A/3,B/3,2*A/3,2*B/3};
    case 'addHole', dcu(end+1,:) = {true,s{2},A/2,B/2,min(A,B)/6,0};
    case 'delCut'
        if isempty(sel), error('Select a cutout row first.'); end
        dcu(sel,:) = [];
    otherwise
        pre = {{true,s{1},A/2,B/2,A,B},{true,s{1},0.35*A,0.35*B,0.65*A,0.65*B},{true,s{2},A/2,B/2,min(A,B)/5,0}, ...
            {true,s{1},0,0.4*B,0.2*A,0.6*B},{true,s{4},0.2*A,B/2,60,0.01*A}};
        if k >= 1 && k <= 5, dcu = pre{k}; end
end
end
