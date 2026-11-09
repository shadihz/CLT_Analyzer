function [hole,isNotch] = aqHole(Res)
% Module: plate (private)  |  used by: plateAccuracyQ
% reference feature of a mapped-mesh result: hole [xc yc r] ([Inf Inf 0] = outline without a hole) or the V-notch root [x y 0]
hole = Res.hole; if isempty(hole), hole = [Inf Inf 0]; end   % empty = quadrilateral outline without a hole
isNotch = isfield(Res,'notch'); if isNotch, hole = [Res.notch(1:2) 0]; end         % V-notch: distances are measured from the root point
end
