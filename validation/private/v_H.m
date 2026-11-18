function [rows,ws] = v_H(rows)
% H. cutouts (non-rectangular plates)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
P = ssPlateInput(Ri,Li,a,b,16,16);                           % full plate with four edge constraints
P.cons(2) = struct('x1',a/2,'y1',0,'x2',a/2,'y2',b,'dof',typeFlags('Simply supported (hard)','v'),'row',2);
P.cons(3).x2 = a/2; P.cons(4).x2 = a/2;                      % supports follow the new outline
P.cut = [1 a/2 0 a b]; P.press = [1 0 0 a b];                % remove the half x > 50
ResC = plateSolve(P);
P2 = ssPlateInput(Ri,Li,a/2,b,8,16); P2.press = [1 0 0 a/2 b]; ResS = plateSolve(P2);
rows(end+1,:) = rec('H1 cutout x > 50 equals a 50 x 100 plate: w at (25,50) [mm]',ResS.w(5,9),ResC.w(5,9),1e-8,'identical mesh size');
rows(end+1,:) = rec('H2 pressure acts on the remaining plate only [N]',(a/2)*b,ResC.sumLoad(3),1e-9,'q x remaining area');
rows(end+1,:) = rec('H3 vertical equilibrium with a cutout',0,abs(ResC.sumLoad(3)+ResC.sumReact(3))/abs(ResC.sumLoad(3)),1e-6,'absolute');
P = ssPlateInput(Ri,Li,a,b,32,32); P.cut = [2 a/2 b/2 20 0]; ResH = plateSolve(P);
[ii,jj] = ndgrid(1:32,1:32); inside = ((ii-0.5)*(a/32) - a/2).^2 + ((jj-0.5)*(b/32) - b/2).^2 <= 20^2;
rows(end+1,:) = rec('H4 circular hole: removed elements = elements with the centre inside',nnz(inside),32*32 - nnz(ResH.active),0,'exact count');
rows(end+1,:) = rec('H5 circular hole r = 20: removed area [mm2]',pi*20^2,a*b - nnz(ResH.active)*(a/32)*(b/32),0.06,'staircase approximation');
P = ssPlateInput(Ri,Li,a,b,16,16,'Clamped'); P.lines = [2 0 0 0 100 0];     % in-plane shear on the right edge, no in-plane support
accepted = true; try, plateSolve(P); catch ME, accepted = ~contains(ME.message,'In-plane loads'); end
rows(end+1,:) = rec('H6 in-plane load without any in-plane constraint is rejected',1,double(~accepted),0,'must stop with a message');
P = ssPlateInput(Ri,Li,a,b,16,16,'Fixed (all DOF)'); P.lines = [2 0 0 0 100 0]; ResF = plateSolve(P);
rows(end+1,:) = rec('H7 in-plane load on fixed edges: force equilibrium',0,norm(ResF.sumLoad + ResF.sumReact + [ResF.springF 0])/norm(ResF.sumLoad),1e-6,'all force components (absolute)');
ws = struct();
ws.ResH = ResH;
end
