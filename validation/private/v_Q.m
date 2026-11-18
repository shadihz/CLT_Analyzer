function [rows,ws] = v_Q(rows)
% Q. accuracy report (roadmap A6)
fx_ = fixture('A'); Ri = fx_.Ri; h = fx_.h;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
fx_ = fixture('P'); cvS = fx_.cvS; ssP = fx_.ssP;
PQ = ssPlateInput(Ri,Li,a,b,16,16); sg0 = plateSingularities(PQ,plateSolve(PQ));
rows(end+1,:) = rec('Q1 singularities: a plain simply supported plate has none',0,numel(sg0),0,'count');
PQ.cut = [1 50 50 100 100]; ResQ = plateSolve(PQ); sgL = plateSingularities(PQ,ResQ);
rows(end+1,:) = rec('Q2 singularities: an L-shaped plate has exactly one re-entrant corner',1,numel(sgL),0,'count');
rows(end+1,:) = rec('Q3 singularities: the L-shape corner is at (50, 50) [mm]',0,hypot(sgL(1).x - 50,sgL(1).y - 50),1e-9,'location');
PQ.cut = [1 37.5 37.5 62.5 62.5]; sgO = plateSingularities(PQ,plateSolve(PQ));
rows(end+1,:) = rec('Q4 singularities: a central rectangular opening has four re-entrant corners',4,numel(sgO),0,'count');
PQ = ssPlateInput(Ri,Li,a,b,32,32); PQ.cut = [2 50 50 20 0]; sgH = plateSingularities(PQ,plateSolve(PQ));
rows(end+1,:) = rec('Q5 singularities: a circular hole is ONE entry (staircase corners are not listed)',1,numel(sgH),0,'count');
rows(end+1,:) = rec('Q6 singularities: removed area of the hole against the exact circle',(124*(a/32)^2 - pi*400)/(pi*400),sgH(1).dev,1e-9,'124 removed elements (check H4)');
PQ = ssPlateInput(Ri,Li,a,b,16,16); PQ.pts = [30 40 0 0 100 0 0]; sgP = plateSingularities(PQ,plateSolve(PQ));
rows(end+1,:) = rec('Q7 singularities: a point load is flagged at its position (distance [mm])',0,hypot(sgP(1).x - 30,sgP(1).y - 40),1e-9,'location');
PQ = ssPlateInput(Ri,Li,a,b,16,16); PQ.cut = [1 50 50 100 100]; ResQ = plateSolve(PQ);
accQ = plateAccuracy(PQ,ResQ,h,plateLinearityCheck(ResQ,h,false),[],{'near',51,51;'far',10,10});
rows(end+1,:) = rec('Q8 accuracy report: a maximum 1.4 mm from the re-entrant corner is NEAR, one far away is not',1,double(accQ.near(1) && ~accQ.near(2)),0,'within 3 element sizes');
rows(end+1,:) = rec('Q9 accuracy report without a convergence study asks for one',1,double(any(contains(string(accQ.lines),'Convergence study'))),0,'text');
ResS = plateSolve(ssP); accC = plateAccuracy(ssP,ResS,h,plateLinearityCheck(ResS,h,false),cvS,cell(0,3));
rows(end+1,:) = rec('Q10 accuracy report with a convergence study quotes the extrapolated comparison',1,double(any(contains(string(accC.lines),'extrapolated'))),0,'text');
ws = struct();
ws.PQ = PQ;
end
