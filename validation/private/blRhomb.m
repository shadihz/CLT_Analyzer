function PS = blRhomb(b,n)
% simply supported (hard) rhombic plate of Huang et al. 1995 (group BU / BX): side 100, skew b deg, thickness 0.1, nine-node n x n,
% five modes; u, v free (BU10 setup)
c = 100; [ABD,As] = blIso(1e4,0.3,0.1); C = [0 0; c 0; c + c*sind(b) c*cosd(b); c*sind(b) c*cosd(b)]; hS = logical([0 0 1 1 0]); z = zeros(0,6);
cs = struct('x1',{0,0,C(2,1),C(4,1)},'y1',{0,0,0,C(4,2)},'x2',{C(4,1),c,C(3,1),C(3,1)},'y2',{C(4,2),0,C(3,2),C(3,2)}, ...
    'dof',{hS,typeFlags('Simply supported (hard)','h'),hS,typeFlags('Simply supported (hard)','h')},'row',{1,2,3,4});
cs(1).tang = [sind(b) cosd(b)]; cs(3).tang = cs(1).tang;
PS = struct('a',max(C(:,1)),'b',C(3,2),'ABD',ABD,'As',As,'cons',cs,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z, ...
    'stab',false,'analysis','modal','nmodes',5,'I',2e-9*[0.1 0 0.1^3/12],'corners',C,'map',[n n],'order',9);
end
