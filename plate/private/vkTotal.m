function [tx,ty,vk] = vkTotal(tx,ty,d0,G1,G2)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ, plateNLStrain, plateNLStrainQ, nlShearTangent
% von Karman terms with an initial imperfection w0 (roadmap X79, stress free at d = 0): tx, ty in = slopes w,x, w,y of the displacement,
% out = slopes of w + w0 (they enter Bbar, the internal force and the tangent); vk = the membrane strain 1/2 (theta + theta0)^2 -
% 1/2 theta0^2, rows [xx yy 2xy]. d0 = element DOF of w0 (E x ne, zeros without imperfection: then vk is today's 1/2 theta^2 exactly)
ax = sum(d0.*G1,2); ay = sum(d0.*G2,2); tx = tx + ax; ty = ty + ay;
vk = 0.5*[tx.^2 - ax.^2, ty.^2 - ay.^2, 2*(tx.*ty - ax.*ay)];
end
