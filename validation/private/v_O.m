function [rows,ws] = v_O(rows)
% O. linearity check (accuracy policy: model-form error)
fx_ = fixture('A'); h = fx_.h;
fx_ = fixture('J'); ResJ = fx_.ResJ;
cLin = plateLinearityCheck(ResJ,h);
rows(end+1,:) = rec('O1 linearity check: ratio = max |w| / thickness',max(abs(ResJ.w(:)))/h,cLin.ratio,1e-12,'definition');
rows(end+1,:) = rec('O2 linearity check: w = 4 h is flagged NOT VALID (level 2)',2,cLin.level,0,'level');
rows(end+1,:) = rec('O3 linearity check, held edges: w = 0.3 h is a caution (level 1)',1,plateLinearityCheck(struct('w',[0 0.3*h]),h).level,0,'level');
rows(end+1,:) = rec('O4 linearity check, held edges: w = 0.1 h is fine (level 0)',0,plateLinearityCheck(struct('w',[0 0.1*h]),h).level,0,'level');
rows(end+1,:) = rec('O5 linearity check, free in-plane edges: w = 1 h is a caution (level 1)',1,plateLinearityCheck(struct('w',[0 1*h]),h,false).level,0,'calibrated limits');
rows(end+1,:) = rec('O6 linearity check, free in-plane edges: w = 2 h is NOT VALID (level 2)',2,plateLinearityCheck(struct('w',[0 2*h]),h,false).level,0,'calibrated limits');
ws = struct();
end
