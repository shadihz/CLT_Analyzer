function st = cornerInv(C,xy)
% Module: plate (private)  |  used by: stPoints, quadAttract
% (s, t) of the point xy on the four-sided plate with corners C (4 x 2): Newton steps on the bilinear corner map of plateSkewMesh,
% x = (1-s)(1-t) C1 + s(1-t) C2 + s t C3 + (1-s) t C4
st = [0.5 0.5];
for it = 1:20
    s = st(1); t = st(2); x = (1-s)*(1-t)*C(1,:) + s*(1-t)*C(2,:) + s*t*C(3,:) + (1-s)*t*C(4,:);
    J = [(1-t)*(C(2,:) - C(1,:)) + t*(C(3,:) - C(4,:)); (1-s)*(C(4,:) - C(1,:)) + s*(C(3,:) - C(2,:))]';
    st = st - (J\(x - xy(:)')')';
end
end
