function rv = dlRv(dist,cv)
% Lin 2000's random inputs as monteCarlo / reliability inputs (material row 1, means = the current values): E1 E2 G12 G13 G23 nu12,
% one thickness for all 24 plies (Lin Eq. 1), Xt Xc Yt Yc S; cv = the 12 COVs in the order of dlLam. Module: validation (private), v_DL
pr = {'E1','E2','G12','G13','G23','nu12','','Xt','Xc','Yt','Yc','S'};
rv = struct('kind',{},'mat',{},'prop',{},'comp',{},'plies',{},'dist',{},'cov',{});
for i = [1:6 8:12], rv(end+1) = struct('kind','mat','mat',1,'prop',pr{i},'comp',[],'plies',[],'dist',dist,'cov',cv(i)); end %#ok<AGROW>
rv(end+1) = struct('kind','thick','mat',[],'prop','','comp',[],'plies',1:24,'dist',dist,'cov',cv(7));
end
