function r = loDD(m,F)
% LODD  the double-double objectives of Analysis > Layup optimisation (roadmap X33): 'ddStrength' the strongest [+-Phi/+-Psi]
% (1 deg grid and refinement, plies for strength), 'ddPlies' the thinnest DD for strength and buckling of the simply supported plate
% a x b of Analysis > Plate (2.5 deg grid). r as modelLayupOpt's, with r.full (repeated stacks), r.map, r.mapVal (map column shown).
% Module: gui (private)  |  used by: modelLayupOpt
s = m.lo; e = m.res; pl = []; if strcmp(s.obj,'ddPlies'), pl = struct('a',m.plate.a,'b',m.plate.b); end
o = struct('step',ternary(isempty(pl),1,2.5),'t',s.t,'sf',s.sf,'mn',s.mn,'refine',isempty(pl));
if s.ddReal, o.real = ternary(isempty(pl),max(1,round(str2double(strtok(s.plies))/4)),'auto'); o.step = 2.5; o.refine = false; end   % the real stack (X34)
D = ddSearch(e.M,s.mat,pl,m.loads(:),e.H,F,o);
[~,o] = sortrows(D.map(:,[3 5]),[-1 2]); col = 3; if ~isempty(pl), [~,o] = sort(D.map(:,5)); col = 5; end
A = D.map(o(1:min(10,end)),:); if isempty(pl) && ~s.ddReal, A = [D.refined.ang D.refined.R NaN 4*s.sf/D.refined.R NaN; A]; end
np = 4*ceil(A(:,5)/4 - 1e-9); k = (1:size(A,1))'; lamB = A(:,4).*(np/4).^3/s.sf; lamF = A(:,3).*np/4/s.sf;
gov = repmat({'failure'},numel(k),1); gov(lamB < lamF) = {'buckling'};
lay = arrayfun(@(j) sprintf('[+-%.4g/+-%.4g]_%dT (%d plies)',A(j,1),A(j,2),np(j)/4,np(j)),k,'UniformOutput',false);
r = struct('designs',[],'mat',s.mat,'t',s.t,'sig',{loSig(m)},'ok',true,'map',D.map,'mapVal',col, ...
    'data',{[arrayfun(@(j) sprintf('%d',j),k,'UniformOutput',false) lay num2cell(A(:,col)) num2cell(lamB) num2cell(lamF) gov repmat({NaN},numel(k),6) repmat({''},numel(k),2)]});
r.full = cell2mat(arrayfun(@(j) repmat([A(j,1) -A(j,1) A(j,2) -A(j,2)],1,max(np)/4),k,'UniformOutput',false)); r.np = np;
r.plot = struct('full',r.full(1,1:np(1)),'crit',NaN,'title',sprintf('Best: %s',lay{1}));
r.msg = sprintf(['Layup optimisation (double-double): %s. Homogenized laminate (ply strains = mid-plane strains; buckling D = A h^2/12, ' ...
    'simply supported, Galerkin); a thin real DD stack is weaker (B coupling): check it with the laminate analysis.'],lay{1});
if s.ddReal, r.msg = sprintf('Layup optimisation (double-double): %s. Real stack (coupling B and moments included; buckling with D* = D - B A^-1 B, simply supported, Galerkin).',lay{1}); end
end
