function [FI,SR,mode] = fcTsaiWu(sm,sh,S,f12)
% Module: failure (private)  |  used by: failCalc
% Tsai-Wu for every row; S = [Xt Xc Yt Yc S] per row (with the transverse shear strengths [.. R S13], X77), f12 = normalised F12*
F11 = 1./(S(:,1).*S(:,2)); F22 = 1./(S(:,3).*S(:,4)); Pd = [F11, f12*sqrt(F11.*F22), F22, 1./S(:,5:end).^2];
p = [1./S(:,1) - 1./S(:,2), 1./S(:,3) - 1./S(:,4)]; s = sm + sh;
FI = qformV(Pd,s,s) + p(:,1).*s(:,1) + p(:,2).*s(:,2);
SR = branchSRV(Pd,p,sm,sh,[0 0]); mode = repmat({'Combined (Tsai-Wu)'},size(sm,1),1);
end
