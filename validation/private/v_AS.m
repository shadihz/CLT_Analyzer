function [rows,ws] = v_AS(rows)
% AS. RZT in the error indicator, the accuracy report and the trust notes (roadmap D5 stage 3)
fx_ = fixture('AA'); RA = fx_.RA; q0A = fx_.q0A;
fx_ = fixture('AH'); hasE = fx_.hasE;
fx_ = fixture('AL'); LL = fx_.LL; RL = fx_.RL;
fx_ = fixture('AR'); LSw = fx_.LSw; PR10 = fx_.PR10; PR8 = fx_.PR8; R8 = fx_.R8; RZs = fx_.RZs; RsR10 = fx_.RsR10;
[~,eAS1] = plateErrorIndicator(PR8,R8);
rows(end+1,:) = rec('AS1 error indicator on an RZT result: constant stress state gives zero',0,eAS1,1e-8,'estimate from the membrane and bending resultants; the zigzag gradients are not in it');
PU = ssPlateInput(RA,LSw,10,10,8,8); PU.press = [q0A 0 0 10 10]; PU.theory = 'rzt'; PU.rzt = RZs; [~,adU,RsU] = plateMeshAdapt(PU,0.05);
rows(end+1,:) = rec('AS2 error-target mesh with RZT, Pagano sandwich a/h = 10 under uniform pressure: target met, w against 3-D elasticity (normalised)',3.3177,100*1e4/(q0A*10^4)*max(abs(RsU.w(:)))*adU.met,0.01,sprintf('%d rounds, %d x %d; reference = benchmark row V1',numel(adU.eta),adU.nx(end),adU.ny(end)));
EF = resultEvidence(RL,LL,struct('plate',true,'a',5,'b',5)); ER = resultEvidence(RL,LL,struct('plate',true,'a',5,'b',5,'rzt',true));
rows(end+1,:) = rec('AS3 thick cross-ply plate: the FSDT warning is replaced by the checked RZT accuracy when RZT is used (1 = yes)',1, ...
    double(hasE(EF,'first-order shear theory was') && ~any(contains(ER.text,'first-order shear theory was')) && any(contains(ER.text,'refined zigzag'))),0,'trust notes');
accR = plateAccuracy(PR10,RsR10,1,plateLinearityCheck(RsR10,1,false),[]);
rows(end+1,:) = rec('AS4 accuracy report of an RZT result names the theory (1 = yes)',1,double(any(contains(accR.lines,'refined zigzag (RZT)')) && ~any(contains(accR.lines,'first-order shear (Mindlin)'))),0,'model form');
ws = struct();
end
