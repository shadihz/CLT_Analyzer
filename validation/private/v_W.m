function [rows,ws] = v_W(rows)
% W. plates with four straight edges: skew / rotated outlines and inclined supports (roadmap B2)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
PW = ssPlateInput(Ri,Li,100,100,16,16); PW.press = [0.01 -1e4 -1e4 1e4 1e4]; PW.pts = zeros(0,7); PW.lines = zeros(0,6); PW.ipatch = zeros(0,6); PW.map = [16 16];
edW = [1 2;2 3;4 3;1 4]; wmx = zeros(1,4); eqW = 0;
for kW = 1:4
    skW = [0 0 30 30]; rtW = [0 25 0 0]; nW = [16 16 16 32];
    CW = [0 0;100 0;100 + 100*tand(skW(kW)) 100;100*tand(skW(kW)) 100]; RW = [cosd(rtW(kW)) -sind(rtW(kW));sind(rtW(kW)) cosd(rtW(kW))]; CW = CW*transpose(RW) + [7 3];
    PW.corners = CW; PW.map = [nW(kW) nW(kW)]; PW.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{},'tang',{});
    for qW = 1:4, p1 = CW(edW(qW,1),:); p2 = CW(edW(qW,2),:); PW.cons(end+1) = struct('x1',p1(1),'y1',p1(2),'x2',p2(1),'y2',p2(2),'dof',[0 0 1 1 0],'row',qW,'tang',(p2 - p1)/norm(p2 - p1)); end %#ok<AGROW>
    RsW = plateSolveSkew(PW); wmx(kW) = max(abs(RsW.w)); eqW = max(eqW,abs(RsW.sumLoad(3) + RsW.sumReact(3))/abs(RsW.sumLoad(3)));
end
PW0 = ssPlateInput(Ri,Li,100,100,16,16); PW0.press = [0.01 0 0 100 100]; RsW0 = plateSolve(PW0);
rows(end+1,:) = rec('W1 square outline through the skew solver equals plateSolve: max |w| difference / max |w|',0,abs(wmx(1) - max(abs(RsW0.w(:))))/max(abs(RsW0.w(:))),1e-6,'same element and mesh');
rows(end+1,:) = rec('W2 rotated square (25 deg) with inclined supports equals the unrotated one: relative difference of max |w|',0,abs(wmx(2)/wmx(1) - 1),1e-9,'rotation invariance');
rows(end+1,:) = rec('W3 skew plate (30 deg): vertical equilibrium |loads + reactions|/|loads| (all four cases)',0,eqW,1e-10,'absolute');
rows(end+1,:) = rec('W4 skew plate (30 deg): max |w| changes by under 2 % when the mesh is doubled (16 to 32)',0,abs(wmx(4)/wmx(3) - 1),0.02,'mesh convergence');
ws = struct();
end
