function [FI,SR,mode] = fcHashin(sm,sh,S)
% Module: failure (private)  |  used by: failCalc
% Hashin (2-D) for every row; S = [Xt Xc Yt Yc S] per row; transverse shear strength S23 = Yc/(2 tan 53 deg) (fracture plane 53 deg,
% as LaRC03): an assumption, not an input
S23 = S(:,4)/(2*tand(53)); o = zeros(size(sm,1),1); iS = 1./S(:,5).^2; z = [o o];
Pft = [1./S(:,1).^2, o, o, iS]; Pfc = [1./S(:,2).^2, o, o, o]; Pmt = [o, o, 1./S(:,3).^2, iS]; Pmc = [o, o, 1./(2*S23).^2, iS];
pmc = [o, ((S(:,4)./(2*S23)).^2 - 1)./S(:,4)]; s = sm + sh;
t1 = s(:,1) >= 0; t2 = s(:,2) >= 0;
f1 = t1.*qformV(Pft,s,s) + ~t1.*qformV(Pfc,s,s); f2 = t2.*qformV(Pmt,s,s) + ~t2.*(qformV(Pmc,s,s) + pmc(:,2).*s(:,2));
f1(isnan(s(:,1)) | isnan(s(:,2))) = NaN; f2(isnan(s(:,1)) | isnan(s(:,2))) = NaN;      % 0*NaN stays NaN, as the row loop
FI = max(f1,f2);
nm = {'Fibre compression','Fibre tension','Matrix compression','Matrix tension'};
k = (f1 >= f2).*(1 + t1) + ~(f1 >= f2).*(3 + t2); mode = reshape(nm(k),[],1);
SR = min([branchSRV(Pft,z,sm,sh,[1 0]), branchSRV(Pfc,z,sm,sh,[-1 0]), branchSRV(Pmt,z,sm,sh,[0 1]), branchSRV(Pmc,pmc,sm,sh,[0 -1])],[],2);
end
