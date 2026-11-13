function seg = consFeatures(P)
% Module: plate (private)  |  used by: featureDist
% grading features of the loads and constraints as segments [x1 y1 x2 y2] (a point as a zero-length one): point loads with a non-zero
% force or moment, point supports holding w, fixed or clamped edges (both rotations or both in-plane displacements held)
seg = zeros(0,4);
if isfield(P,'pts') && ~isempty(P.pts), p = P.pts(any(abs(P.pts(:,3:7)) > 0,2),1:2); seg = [p p]; end
c = P.cons(:); if isempty(c), return; end
xy = [[c.x1]' [c.y1]' [c.x2]' [c.y2]']; F = vertcat(c.dof); pt = xy(:,1) == xy(:,3) & xy(:,2) == xy(:,4);
use = (pt & F(:,3)) | (~pt & ((F(:,4) & F(:,5)) | (F(:,1) & F(:,2))));
seg = [seg; xy(use,:)];
end
