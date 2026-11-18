function [rows,ws] = v_AH(rows)
% AH. the reliability advisory says NOT VALIDATED outside the range of the data
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('AA'); LN = fx_.LN; LS = fx_.LS; RN = fx_.RN; RS = fx_.RS;
fx_ = fixture('AD'); Lq = fx_.Lq; Rq = fx_.Rq;
fx_ = fixture('C'); Li = fx_.Li;
fx_ = fixture('PRE'); H = fx_.H;
fx_ = fixture('Y'); MoY = fx_.MoY;
hasE = @(e,t) double(any(strcmp(e.level,'NOT VALIDATED') & contains(e.text,t)));
rows(end+1,:) = rec('AH1 laminate first-ply failure stays flagged as not a laminate strength (1 = yes)',1,hasE(resultEvidence(Ri,Li),'LAMINATE'),0,'WWFE tubes');
rows(end+1,:) = rec('AH2 honeycomb core is flagged (1 = yes)',1,hasE(resultEvidence(RN,LN),'not a solid foam'),0,'tests on foam and cork only');
rows(end+1,:) = rec('AH3 foam core with test data is not flagged as a core problem (1 = yes)',1,1 - hasE(resultEvidence(RS,LS),'not a solid foam'),0,'Steeves and Fleck, Fagerberg');
rows(end+1,:) = rec('AH4 thick ordinary plate is flagged (1 = yes)',1,hasE(resultEvidence(Rq,Lq,struct('plate',true,'a',5,'b',5)),'thick'),0,'side / h = 5');
LbK = makeLaminate(MoY,'orthoY',[0 0 90 90 90 90 0 0],0.25); RbK = cltAnalyze(MoY,LbK,zeros(6,1),0,H);
LtK = makeLaminate(MoY,'orthoY',[0 90 0 90 90 0 90 0],0.125); RtK = cltAnalyze(MoY,LtK,zeros(6,1),0,H);
rows(end+1,:) = rec('AH5 thick ply blocks flagged for notched strength (1 = yes)',1,hasE(resultEvidence(RbK,LbK,struct('notch',[6 500 1 3])),'ply blocks'),0,'Wisnom and Hallett');
rows(end+1,:) = rec('AH6 hole outside the tested range flagged (1 = yes)',1,hasE(resultEvidence(RtK,LtK,struct('notch',[60 500 1 3])),'outside the tested'),0,'2.5 to 26 mm');
rows(end+1,:) = rec('AH7 default d0, a0 flagged (1 = yes)',1,hasE(resultEvidence(RtK,LtK,struct('notch',[6 500 1 4])),'default values'),0,'not fitted');
rows(end+1,:) = rec('AH8 fitted d0, a0 inside the range is reported as tested (1 = yes)',1,1 - hasE(resultEvidence(RtK,LtK,struct('notch',[6 500 1.2 3.5])),'Notched strength'),0,'Nuismer and Whitney');
ws = struct();
ws.LtK = LtK;
ws.RtK = RtK;
ws.hasE = hasE;
end
