function [rows,ws] = v_AO(rows)
% AO. mesh advisor (roadmap B6): scenario rules (level 1), error indicator and adaptive mesh (level 2)
fx_ = fixture('AL'); LL = fx_.LL; RL = fx_.RL;
PA = ssPlateInput(RL,LL,300,200,24,16); PA.press = [0.01 0 0 300 200];
PO = PA; PO.cut = [2 150 100 30 0 0]; [xO,yO] = plateMeshAdvice(PO,4); dxO = diff(xO); dyO = diff(yO);
inX = (xO(1:end-1) + xO(2:end))/2 >= 120 & (xO(1:end-1) + xO(2:end))/2 <= 180; inY = (yO(1:end-1) + yO(2:end))/2 >= 70 & (yO(1:end-1) + yO(2:end))/2 <= 130;
rows(end+1,:) = rec('AO1 hole: the elements across the hole are smaller than the rest, in x and in y (1 = yes)',1,double(mean(dxO(inX)) < 0.6*mean(dxO(~inX)) && mean(dyO(inY)) < 0.6*mean(dyO(~inY))),0,'scenario rule');
PO2 = PA; PO2.pts = [200 50 0 0 -100 0 0]; [xO2,yO2] = plateMeshAdvice(PO2,4); iX = find(xO2 <= 200,1,'last'); iY = find(yO2 <= 50,1,'last');
rows(end+1,:) = rec('AO2 point load: the elements under the load are the smallest (1 = yes)',1,double(xO2(iX+1) - xO2(iX) <= 1.05*min(diff(xO2)) && yO2(iY+1) - yO2(iY) <= 1.05*min(diff(yO2))),0,'scenario rule');
PO3 = PA; PO3.cons = PA.cons(1); PO3.cons.dof = typeFlags('Clamped','v'); xO3 = plateMeshAdvice(PO3,4);
rows(end+1,:) = rec('AO3 clamped left edge, free right edge: elements at x = 0 smaller than at x = a (1 = yes)',1,double(xO3(2) - xO3(1) < 0.5*(xO3(end) - xO3(end-1))),0,'boundary layer');
[xO4,yO4] = plateMeshAdvice(PA,4);
rows(end+1,:) = rec('AO4 simply supported plate under pressure, nothing to grade toward: uniform lines (max error) [mm]',0,max([abs(xO4 - linspace(0,300,25)) abs(yO4 - linspace(0,200,17))]),1e-9,'');
okO5 = true;
for vO = {xO,300,24; yO,200,16; xO2,300,24; xO3,300,24}'
    t_ = vO{1}; okO5 = okO5 && numel(t_) == vO{3} + 1 && t_(1) == 0 && t_(end) == vO{2} && all(diff(t_) > 0) && max(diff(t_))/min(diff(t_)) <= 4*(1 + 1e-6);
end
rows(end+1,:) = rec('AO5 advised lines: same element count, from 0 to the plate size, increasing, size ratio at most the one asked (1 = yes)',1,double(okO5),0,'');
PO6 = struct('a',100,'b',80,'nx',10,'ny',8,'xs',gradedLines(100,10,4,'start'),'ys',gradedLines(80,8,3,'ends'),'ABD',RL.ABD,'As',shearStiffness(RL,LL,5/6), ...
    'cons',struct('x1',{0,0,100},'y1',{0,0,0},'x2',{0,0,100},'y2',{80,0,80},'dof',{[1 0 1 1 1],[1 1 1 1 1],[0 0 1 1 1]},'row',{1,2,3}), ...
    'press',zeros(0,5),'pts',zeros(0,7),'lines',[2 0 80 10 0 0],'ipatch',zeros(0,6),'NM',zeros(6,1),'stab',false);
[~,etaO6] = plateErrorIndicator(PO6,plateSolve(PO6));
rows(end+1,:) = rec('AO6 constant stress state on a graded mesh: the error indicator is zero',0,etaO6,1e-8,'patch test of the indicator');
PS = ssPlateInput(RL,LL,200,200,8,8); PS.press = [0.01 0 0 200 200]; [~,eS8] = plateErrorIndicator(PS,plateSolve(PS));
PS16 = PS; PS16.nx = 16; PS16.ny = 16; [~,eS16] = plateErrorIndicator(PS16,plateSolve(PS16));
rows(end+1,:) = rec('AO7 halving the elements lowers the error estimate by about half (ratio fine / coarse)',0.5,eS16/eS8,0.25,sprintf('%.3g -> %.3g',eS8,eS16));
D_ = RL.ABD(4:6,4:6); wN = 0;
for mO = 1:2:99, for nO = 1:2:99, wN = wN + 16*0.01/(pi^6*mO*nO)*sin(mO*pi/2)*sin(nO*pi/2)/(D_(1,1)*(mO/200)^4 + 2*(D_(1,2) + 2*D_(3,3))*(mO/200)^2*(nO/200)^2 + D_(2,2)*(nO/200)^4); end, end
[~,adS,RsS] = plateMeshAdapt(PS,0.05);
rows(end+1,:) = rec('AO8 adaptive mesh meets a 5 percent target, and its centre deflection matches the Navier series [mm]',wN,max(abs(RsS.w(:)))*adS.met,0.02,sprintf('%d rounds, %d x %d',numel(adS.eta),adS.nx(end),adS.ny(end)));
mO9 = struct('X',[300*ones(9,1) linspace(0,200,9)']); [PO9,~] = edgeTensionInput(RL,LL,300,200,mO9); PO9.pts = zeros(0,7); PO9.lines = [2 0 200 10 0 0];
PO9.nx = 12; PO9.ny = 8; PO9.cut = [2 150 100 30 0 0]; [PA9,adO9] = plateMeshAdapt(PO9,0.02,struct('maxIter',3));
PU9 = PO9; PU9.nx = PA9.nx; PU9.ny = PA9.ny; PU9.xs = []; PU9.ys = []; [~,eU9] = plateErrorIndicator(PU9,plateSolve(PU9));
rows(end+1,:) = rec('AO9 hole in tension: the adapted mesh has a smaller error than a uniform mesh with the same elements (1 = yes)',1,double(adO9.eta(end) < eU9),0,sprintf('%.3g against %.3g, %d x %d',adO9.eta(end),eU9,PA9.nx,PA9.ny));
PO10 = PA; PO10.mapOn = true; PO10.map = [8 8 4 1.5]; gotO = '';
try, plateMeshAdapt(PO10,0.05); catch ME, gotO = ME.identifier; end
rows(end+1,:) = rec('AO10 the mapped or four-sided mesh is refused with plateMeshAdapt:mesh (1 = yes)',1,double(strcmp(gotO,'plateMeshAdapt:mesh')),0,'grid meshes only');
[~,adO11] = plateMeshAdapt(PS,1e-4,struct('maxEl',2000));
rows(end+1,:) = rec('AO11 an unreachable target stops at the element limit and says so (1 = yes)',1,double(~adO11.met && adO11.nel(end) <= 2000 && contains(adO11.msg,'element limit')),0,adO11.msg);
ws = struct();
ws.PO6 = PO6;
end
