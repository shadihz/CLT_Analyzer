function C = plateOutline(p)
% PLATEOUTLINE  vertices [x y] of the free outline; a negative or missing coordinate is an error (the plate lies in x, y >= 0;
% old GUI triOutline).
% Module: gui (private)  |  used by: plateGeometry
C = reshape(cell2mat(p.outline),[],2);
if any(~isfinite(C(:))) || any(C(:) < 0), error('Free outline: the vertices need x, y >= 0 (finite numbers).'); end
end
