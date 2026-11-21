function P = dtRect(M,H,C,ph,ro,cmp)
% group DT (roadmap X80): four-sided plate with corners C (a rectangle, possibly rotated by ph deg in its plane), [0/90/45/-45]s of
% 0.125 mm plies turned by ph, 12 x 8 4-node elements; hard simple supports in the edge frames (flags [u_t u_n w b_t b_n], tang = edge
% direction): all edges with u_n held (pressure case), or cmp true: the edges 4-1 and 2-3 (loaded) without u_n and u_t held at corner 1
L = makeLaminate(M,M.name{1},[0 90 45 -45 -45 45 90 0] + ph,0.125); R = cltAnalyze(M,L,zeros(6,1),0,H);
P = biPlate(R,L,max(C(:,1)) - min(C(:,1)),max(C(:,2)) - min(C(:,2)),12,8,ro); P.corners = C; P.map = [12 8];
e = [1 2; 2 3; 3 4; 4 1]; t = C(e(:,2),:) - C(e(:,1),:); t = t./hypot(t(:,1),t(:,2)); f = repmat({logical([0 1 1 1 0])},1,4);
if nargin > 5 && cmp, f([2 4]) = {logical([0 0 1 1 0])}; end
P.cons = struct('x1',num2cell(C(e(:,1),1))','y1',num2cell(C(e(:,1),2))','x2',num2cell(C(e(:,2),1))','y2',num2cell(C(e(:,2),2))','dof',f,'row',{1,2,3,4}, ...
    'tang',{t(1,:),t(2,:),t(3,:),t(4,:)});
if nargin > 5 && cmp, P.cons(5) = struct('x1',C(1,1),'y1',C(1,2),'x2',C(1,1),'y2',C(1,2),'dof',logical([1 0 0 0 0]),'row',5,'tang',t(1,:)); end
end
