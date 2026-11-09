function refuseSecantQ(PQ)
% Module: plate (private)  |  used by: plateSolveQ
% nonlinear in-plane shear (roadmap E9) is not available on the quadrilateral, hole and skew meshes yet
if isfield(PQ,'sec') && ~isempty(PQ.sec), error('plateSolveQ:secant','Nonlinear in-plane shear is not available on the quadrilateral, hole and skew meshes yet: switch option 7 off or use the rectangular grid.'); end
end
