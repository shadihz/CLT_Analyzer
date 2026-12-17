function r = modelLayupOpt(m)
% MODELLAYUPOPT  the layup optimisation of m.lo for the analysed model (pure; plan W2b S6, old GUI runLayupOpt): plate a x b of
% m.plate, the laminate loads, environment and failure settings (a mechanism criterion searches with Tsai-Wu). r.data (designs
% table, the columns of Results > Layup optimisation), r.msg (status line), r.ok (a design found), r.plot (best stack and its critical ply), r.designs, r.mat, r.t,
% r.sig (inputs, loSig). Errors carry the reason.
% Module: gui (public)  |  used by: loRun, validation
s = m.lo; e = m.res;
if isempty(e.R), error('run the laminate analysis first (step 1).'); end
F = e.F; if F.crit == 6, F.crit = 4; end
if startsWith(s.obj,'dd'), r = loDD(m,F); if s.feOn, r = loRerank(m,r); end, return; end   % double-double (X33); FE re-ranking (X32b)
if s.single || any(m.loads(4:6)), r = loStack(m,F); if s.feOn, r = loRerank(m,r); end, return; end   % moments, single plies (X34)
ol = struct('objective',s.obj,'plies',str2double(strsplit(strtrim(s.plies))),'t',s.t,'sf',s.sf,'contig',s.contig,'min10',s.min10, ...
    'outer45',s.outer,'no090',s.n090,'maxShare',s.share/100,'mn',s.mn,'top',max(10,s.feOn*(s.feK + 1)),'angles',str2double(strsplit(strtrim(s.ang))));
if any(isnan(ol.plies)), error('Plies: one number (or min and max), multiples of 4.'); end
if any(isnan(ol.angles)), error('Angles: numbers separated by spaces, e.g. 0 45 90.'); end
Ol = layupOptimise(e.M,s.mat,struct('a',m.plate.a,'b',m.plate.b),m.loads(:),e.H,F,ol);
r = struct('designs',Ol.designs,'mat',s.mat,'t',s.t,'sig',{loSig(m)},'data',{{}},'ok',false,'plot',[], ...
    'msg','Layup optimisation: no design satisfies the rules (and, for the fewest plies, the loads) in the given range.');
if isempty(Ol.designs), return; end
[r.data,r.msg] = loTable(Ol,F.crit,strcmp(s.obj,'minplies')); r.ok = true;
r.full = [Ol.designs fliplr(Ol.designs)]; r.np = repmat(size(r.full,2),size(r.full,1),1);
r.plot = struct('full',[Ol.designs(1,:) fliplr(Ol.designs(1,:))],'crit',Ol.critPly(1,F.crit),'title',sprintf('Best design, %d plies: objective %.4g',Ol.plies,Ol.lam(1)));
if s.feOn, r = loRerank(m,r); end                                    % FE re-ranking (X32b)
end
