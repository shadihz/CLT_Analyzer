function Xi = triLattice(loops,P,hmax,keep)
% Module: plate (private)  |  used by: plateTriMesh, triGraded
% interior nodes: equilateral lattice of spacing hmax inside the outline (loops{1}) and outside the holes, kept 0.6 hmax away from the
% fixed points P (boundary points and required nodes); keep (optional) = function of the points that selects the ones to keep
o = loops{1}; x0 = min(o); x1 = max(o); dy = hmax*sqrt(3)/2;
[i,j] = ndgrid(0:ceil((x1(1) - x0(1))/hmax) + 1,0:ceil((x1(2) - x0(2))/dy) + 1);
Xi = [x0(1) + hmax*(i(:) + mod(j(:),2)/2), x0(2) + dy*j(:)];
if nargin > 3, Xi = Xi(keep(Xi),:); end
in = inpolygon(Xi(:,1),Xi(:,2),o(:,1),o(:,2));
for k = 2:numel(loops), in = in & ~inpolygon(Xi(:,1),Xi(:,2),loops{k}(:,1),loops{k}(:,2)); end
Xi = Xi(in,:);
d = min(sqrt(max(0,sum(Xi.^2,2) + sum(P.^2,2)' - 2*Xi*P')),[],2); Xi = Xi(d > 0.6*hmax,:);
end
