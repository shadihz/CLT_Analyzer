function s = plateSupports(p)
% PLATESUPPORTS  constraint table -> constraint segments with DOF flags; on the four-sided plate and the free outline an inclined
% segment carries its tangent (flags in the edge frame, see plateSolveQ; old GUI readSupports); a rigid edge row carries
% disp = [u0 v0 0 0 0] (plate.rigidDisp, roadmap X96), the other rows zeros.
% Module: gui (private)  |  used by: modelPlateInput
dc = p.constraints; s.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{},'disp',{});
gen = p.quad(1) || p.tri(1);
for r = 1:size(dc,1)
    fl = logical(cell2mat(dc(r,8:12)));
    if ~dc{r,1} || ~any(fl), continue; end
    xy = cell2mat(dc(r,4:7));
    c = struct('x1',xy(1),'y1',xy(2),'x2',xy(3),'y2',xy(4),'dof',fl,'row',r,'disp',[]);
    c.disp = strcmp(dc{r,2},'Rigid edge (prescribed u, v)')*[p.rigidDisp 0 0 0];   % a rigid edge row moves u, v (X96); others 0
    if gen
        L = hypot(xy(3) - xy(1),xy(4) - xy(2)); c.tang = [];
        if strcmp(orientOf(xy),'p') && L > 1e-9, c.tang = [xy(3) - xy(1) xy(4) - xy(2)]/L; end
        if isempty(s.cons), s.cons = repmat(c,1,0); end
    end
    s.cons(end+1) = c;
end
end
