function ed = notchEdge(shape)
% NOTCHEDGE  edge code of plateNotchOutline for a cutout shape name: 1 bottom, 2 right, 3 top, 4 left, 0 nearest, -k outline edge k
% (old GUI notchEdge).
% Module: gui (private)  |  used by: plateCuts, platePreview
ed = sum((1:4).*strcmp(shape,{'V-notch bottom','V-notch right','V-notch top','V-notch left'})) - sum((1:8).*strcmp(shape,compose('V-notch on outline edge %d',1:8)));
end
