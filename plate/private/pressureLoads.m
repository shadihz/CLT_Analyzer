function F = pressureLoads(F,press,g)
% Module: plate (private)  |  used by: plateLoads
% pressure rows [p x1 y1 x2 y2]: the whole plate exactly (lumped quarters), a patch by 2 x 2 Gauss points inside it
a = g.a; b = g.b; tol = g.tol; nodes = g.nodes; mesh = g.mesh; aE = g.aE; nd = g.nd;
for r = 1:size(press,1)
    pr = press(r,:);
    if pr(1) == 0, continue; end
    if pr(2) <= tol && pr(3) <= tol && pr(4) >= a-tol && pr(5) >= b-tol
        for i = 1:4
            F = F + accumarray(5*(nodes(:,i)-1)+3,pr(1)*mesh.dxE.*mesh.dyE/4.*aE',[nd 1]);
        end
    else
        F = patchLoad(F,g,pr(2:5),3,pr(1));
    end
end
end
