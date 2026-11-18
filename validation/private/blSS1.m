function cons = blSS1(a)
% SS1 of Ochoa and Reddy (Fig. 3.7-1a): on an edge with normal n: u_s = 0, w = 0, phi_s = 0 (u_n and phi_n free)
xy = [0 0 0 a; a 0 a a; 0 0 a 0; 0 a a a]; fl = {logical([0 1 1 0 1]),logical([0 1 1 0 1]),logical([1 0 1 1 0]),logical([1 0 1 1 0])};
cons = struct('x1',num2cell(xy(:,1))','y1',num2cell(xy(:,2))','x2',num2cell(xy(:,3))','y2',num2cell(xy(:,4))','dof',fl,'row',{1,2,3,4});
end
