function [rows,ws] = v_AM(rows)
% AM. animation (roadmap C3): frame factors, large-deflection step history, GIF / MP4 export
fx_ = fixture('AL'); PL = fx_.PL;
fx_ = fixture('B'); k = fx_.k;
FA = plateAnimFrames('mode',24);
rows(end+1,:) = rec('AM1 mode cycle: factors cos(2 pi k/n), +1 to -1, the last frame does not repeat the first (max error)',0,max(abs([FA.f(:) - cos(2*pi*(0:23)'/24); max(FA.f) - 1; min(FA.f) + 1])),1e-12,'oscillating mode shape');
FA = plateAnimFrames('grow',10);
rows(end+1,:) = rec('AM2 buckling growth and linear ramp: rises from 0 to exactly 1 (1 = yes)',1,double(FA.f(1) == 0 && FA.f(end) == 1 && all(diff(FA.f) > 0)),0,'');
PN = PL; PN.press = [0.2 0 0 100 80]; PN.nlin = struct('on',true,'steps',5,'tol',1e-6,'maxit',30); ResN = plateSolve(PN); lamN = ResN.nl.lambda;
FA = plateAnimFrames('steps',12,lamN);
rows(end+1,:) = rec('AM3 large-deflection ramp passes every solved load step and stops at the last (1 = yes)',1,double(all(ismember(lamN,FA.lam)) && max(FA.lam) == lamN(end) && all(diff(FA.lam) >= 0)),0,'no extrapolation');
dN = zeros(numel(lamN),1); for kN = 1:numel(lamN), RkN = plateAtStep(ResN,lamN(kN)); dN(kN) = max(abs(RkN.w(:))) - ResN.nl.wmax(kN); end
RkN = plateAtStep(ResN,1);
rows(end+1,:) = rec('AM4 the stored steps reproduce the solved deflections: each step max |w|, and the full load equals the result (max error) [mm]',0,max([abs(dN); max(abs(RkN.w(:) - ResN.w(:)))]),1e-12,'Res.nl.Uhist');
fA = tempname; frA = arrayfun(@(k) uint8(repmat(25*k,[40 60 3])),1:5,'UniformOutput',false); animWrite([fA '.gif'],frA,10); animWrite([fA '.mp4'],frA,10);
vA = VideoReader([fA '.mp4']); nA = vA.NumFrames; clear vA
rows(end+1,:) = rec('AM5 export writes every frame to GIF and to MP4 (1 = yes)',1,double(numel(imfinfo([fA '.gif'])) == 5 && nA == 5),0,'imwrite, VideoWriter'); delete([fA '.gif'],[fA '.mp4']);
cA = uint8([255 0 0; 0 160 0; 0 0 255]); frA = arrayfun(@(k) repmat(reshape(cA(k,:),1,1,3),[40 60 1]),1:3,'UniformOutput',false); animWrite([fA '.gif'],frA,10);
[gA,mA] = imread([fA '.gif'],3); gA = ind2rgb(gA,mA);
rows(end+1,:) = rec('AM6 a GIF keeps the colours of every frame, not only of the first (max error of frame 3, 0..1)',0,max(abs(squeeze(gA(20,30,:))' - double(cA(3,:))/255)),0.02,'one palette for all frames'); delete([fA '.gif']);
ws = struct();
end
