function g = quadShear(m,Ue,PQ)
% Module: plate (private)  |  used by: plateErrorQ
% assumed (MITC) transverse shear strains [w,x + bx, w,y + by] at the element centres of a general mesh (E x 2); Ue = element DOF
% vectors; MITC3+ elements get their condensed bubble rotations back from t3pElement (they enter the shear at the centroid)
g = zeros(m.E,2); [C,elemFn] = quadElementType(m);
for e = 1:m.E
    xy = m.X(C(e,:),:); ue = Ue(e,:)';
    switch func2str(elemFn)
        case 't3pElement', [~,~,Tb] = t3pElement(xy,PQ,zeros(6,1),[],0); [~,Bs] = plateT3pB(xy,1/3,1/3); ue = [ue; Tb*ue];
        case 't3Element', [~,Bs] = plateT3B(xy,1/3,1/3);
        case 'q9Element', [~,Bs] = plateQ9B(xy,0,0);
        otherwise, [~,Bs] = plateQuadB(xy,0,0);
    end
    g(e,:) = (Bs*ue)';
end
end
