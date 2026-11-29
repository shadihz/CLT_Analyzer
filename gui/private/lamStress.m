function lamStress(tbl,axG,axM,R,L)
% LAMSTRESS  ply strains and stresses at the bottom and top of every ply (table) and the stresses through the thickness.
% Module: gui (private)  |  used by: resultsView
n2 = 2*numel(L.t); sg = @(x) sprintf('%.5g',x*(abs(x) > 1e-10));   % text cells; noise below 1e-10 shown as 0
data = cell(n2,13);
for r = 1:n2
    k = R.layer(r);
    data(r,:) = [{sprintf('%d',k),sprintf('%g',L.th(k)),R.surf{r},sg(R.zpts(r))},arrayfun(sg,[R.epsG(r,:) R.sigG(r,:) R.sigM(r,:)],'UniformOutput',false)];
end
tbl.Data = data;
try, removeStyle(tbl); addStyle(tbl,uistyle('HorizontalAlignment','right'),'column',[1 2 4:13]); catch, end %#ok<NOCOMMA>
lamThrough(axG,R,R.sigG,{'sigma_x','sigma_y','tau_xy'},'Total stresses in laminate axes (x,y)');
lamThrough(axM,R,R.sigM,{'sigma_1','sigma_2','tau_12'},'Total stresses in ply axes (1,2)');
end
