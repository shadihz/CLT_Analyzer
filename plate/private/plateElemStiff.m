function Ke = plateElemStiff(dx,dy,ABD,As)
% Module: plate (private)  |  used by: plateSolve
hx = dx/2; hy = dy/2; g = 1/sqrt(3); Ke = zeros(20);
for xi = [-g g]
    for et = [-g g]
        [Bmb,Bs] = plateB(xi,et,hx,hy);
        Ke = Ke + (Bmb'*ABD*Bmb + Bs'*As*Bs)*hx*hy;
    end
end
Ke = (Ke + Ke')/2;
end
