function [seg,d] = cutFeatures(P,X,Y,d)
% Module: plate (private)  |  used by: featureDist
% grading features of the cutout table: rectangle outlines and V-notch roots as segments [x1 y1 x2 y2] (a root as a zero-length one);
% circles update the distance d of the points (X, Y) directly
seg = zeros(0,4);
if ~isfield(P,'cut'), return; end
for r = 1:size(P.cut,1)
    c = P.cut(r,:);
    if c(1) == 1
        v = [c(2) c(3); c(4) c(3); c(4) c(5); c(2) c(5)]; seg = [seg; v v([2 3 4 1],:)]; %#ok<AGROW>
    elseif c(1) == 2
        d = min(d,abs(hypot(X - c(2),Y - c(3)) - c(4)));
    else
        seg(end+1,:) = c([2 3 2 3]); %#ok<AGROW>
    end
end
end
