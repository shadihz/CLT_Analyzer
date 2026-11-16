function Fa = failAll(R,F)
% Module: failure (public)  |  used by: <GUI>
% evaluate the 5 classical criteria, the mechanism-based criterion (6) and Puck (7, roadmap X56) for all ply surfaces
n2 = size(R.sigMm,1); n = n2/2;
FI = zeros(n2,7); SR = FI; mode = cell(n2,7);
for c = 1:7
    [FI(:,c),SR(:,c),mode(:,c)] = failCalc(R.sigMm,R.sigMh,R.epsMm,R.epsMh,R.mrow,R.Me,F,c);
end
[~,~,~,FIm] = failMech(R.sigMm,R.sigMh,R.epsMm,R.epsMh,R.mrow,R.Me,F);
Fa.FI = FI; Fa.SR = SR; Fa.mode = mode;
Fa.plyFI = zeros(n,7); Fa.plySR = zeros(n,7); Fa.mechPly = zeros(n,7);
for k = 1:n
    Fa.plyFI(k,:) = max(FI(2*k-1:2*k,:),[],1);
    Fa.plySR(k,:) = min(SR(2*k-1:2*k,:),[],1);
    Fa.mechPly(k,:) = max(FIm(2*k-1:2*k,:),[],1);
end
Fa.mechOn = F.mech.on;  Fa.f12 = F.f12;
Fa.names = {'Maximum stress','Maximum strain','Tsai-Hill','Tsai-Wu','Hashin','Mechanism-based','Puck'};
end
