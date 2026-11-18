function [P,q] = edgeTensionInput(R,L,a,b,m)
% in-plane tension q [N/mm] on the edge x = a of a mapped mesh by consistent nodal forces; edge x = 0 held in x, w and rotations locked on both
q = 10; c = struct('x1',{0,0,a},'y1',{0,0,0},'x2',{0,0,a},'y2',{b,0,b},'dof',{[1 0 1 1 1],[1 1 1 1 1],[0 0 1 1 1]},'row',{1,2,3});
P = struct('a',a,'b',b,'ABD',R.ABD,'As',shearStiffness(R,L,5/6),'cons',c,'press',zeros(0,5),'pts',blEdgeForces(m,q),'lines',zeros(0,6),'ipatch',zeros(0,6),'NM',zeros(6,1),'stab',false);
end
