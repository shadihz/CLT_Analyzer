function lamFailTable(tF,tM,R,L,F)
% LAMFAILTABLE  failure index and strength ratio of every ply for the seven criteria (failed plies red) and the mechanism indices.
% Module: gui (private)  |  used by: resultsView
Fa = R.fail; n = numel(L.t); c = F.crit; sg = @(x) sprintf('%.4g',x*(abs(x) > 1e-10)); mn = mechNames();
data = cell(n,18); mdata = cell(n,9); mIds = [1 2 3 4 5 7];
for k = 1:n
    rr = 2*(k-1)+[1 2]; [~,jj] = max(Fa.FI(rr,c)); isF = Fa.plyFI(k,c) >= 1;
    vals = reshape(arrayfun(sg,[Fa.plyFI(k,:); Fa.plySR(k,:)],'UniformOutput',false),1,14);
    data(k,:) = [{sprintf('%d',k),sprintf('%g',L.th(k))},vals,{Fa.mode{rr(jj),c},ternary(isF,'FAILED','ok')}];
    mc = repmat({'off'},1,numel(mIds)); on = find(F.mech.on(mIds)); mc(on) = arrayfun(sg,Fa.mechPly(k,mIds(on)),'UniformOutput',false);
    [mx,im] = max(Fa.mechPly(k,:)); lastC = '-'; if mx > 0, lastC = mn{im}; end
    mdata(k,:) = [{sprintf('%d',k),sprintf('%g',L.th(k))},mc,{lastC}];
end
tF.Data = data; tM.Data = mdata; failRows = find(Fa.plyFI(:,c) >= 1)';
try
    removeStyle(tF); removeStyle(tM);
    addStyle(tF,uistyle('HorizontalAlignment','right'),'column',1:16); addStyle(tM,uistyle('HorizontalAlignment','right'),'column',1:8);
    if ~isempty(failRows), addStyle(tF,uistyle('BackgroundColor',[1 .78 .78]),'row',failRows); end
catch
end
end
