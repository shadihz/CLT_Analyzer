function P = biStrip(R,L,a,b,nx,ny,ro,p)
% strip simply supported at x = 0 and x = a (w held; u, v held at one corner), free long edges, uniform pressure p
P = biPlate(R,L,a,b,nx,ny,ro); P.press = [p 0 0 a b];
P.cons = struct('x1',{0,a,0,a},'y1',{0,0,0,0},'x2',{0,a,0,a},'y2',{b,b,0,0},'dof',{logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4});
end
