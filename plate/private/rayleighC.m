function [C,ray,z] = rayleighC(o,w,M,K)
% Module: plate (private)  |  used by: plateNewmark
% Rayleigh damping C = ray(1) M + ray(2) K with ratio z = o.zeta matched at the first two frequencies w (stiffness-proportional with one)
z = 0; if isfield(o,'zeta'), z = o.zeta; end; C = sparse(size(K,1),size(K,2)); ray = [0 0];
if z > 0
    w1 = w(1); w2 = w(end); if w2 > w1*(1 + 1e-6), ray = [2*z*w1*w2/(w1 + w2), 2*z/(w1 + w2)]; else, ray = [0, 2*z/w1]; end
    C = ray(1)*M + ray(2)*K;
end
end
