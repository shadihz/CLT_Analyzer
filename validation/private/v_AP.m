function [rows,ws] = v_AP(rows)
% AP. refined zigzag theory (roadmap D5 stage 1): zigzag functions and the closed-form gate against 3-D elasticity (runBenchmarks column ErrRZT)
fx_ = fixture('AA'); MSw = fx_.MSw; RA = fx_.RA;
fx_ = fixture('AL'); ML = fx_.ML;
fx_ = fixture('PRE'); H = fx_.H;
fx_ = fixture('Z'); bZ = fx_.bZ;
ZA = rztZigzag(RA,makeLaminate(MSw,{'fA','cA','fA'},[0 0 0],[0.1 0.8 0.1])); tA = diff(RA.z(:));   % LA is reused above for another laminate
rows(end+1,:) = rec('AP1 zigzag function: zero at both faces, slope beta in every ply, core slope > 0 > face slope (max error) [mm]',0, ...
    max(abs([ZA.phi([1 end],:); diff(ZA.phi) - ZA.beta.*tA]),[],'all') + double(~(ZA.beta(2,1) > 0 && ZA.beta(1,1) < 0)),1e-12,'Tessler, Di Sciuva, Gherlone 2009');
LH = makeLaminate(ML,ML.name{1},[0 0 0 0],2.5); RH = cltAnalyze(ML,LH,zeros(6,1),0,H);     % one material, 10 mm thick
rows(end+1,:) = rec('AP2 plies of one material and angle: no zigzag at all (max |phi|) [mm]',0,max(abs(reshape(rztZigzag(RH,LH).phi,[],1))),1e-12,'beta = 0');
PZ = ssPlateInput(RH,LH,100,100,40,40); PZ.As = shearStiffness(RH,LH,1); [XZ,YZ] = ndgrid(2.5*(1:39),2.5*(1:39));
PZ.pts = [XZ(:) YZ(:) zeros(numel(XZ),2) 1e-3*sin(pi*XZ(:)/100).*sin(pi*YZ(:)/100)*6.25 zeros(numel(XZ),2)]; RZ = plateSolve(PZ); sZ = rztNavier(RH,LH,100,100,1e-3);
rows(end+1,:) = rec('AP3 one-material plate a/h = 10: closed-form RZT = FSDT with shear factor 1 of the plate solver, centre w [mm]',RZ.w(21,21),sZ.w,0.005,'40 x 40 mesh, sine load');
eR = @(id) bZ.ErrRZT(strcmp(bZ.id,id)); eF = @(id) bZ.Err(strcmp(bZ.id,id));
rows(end+1,:) = rec('AP4 GATE sandwich a/h = 4: closed-form RZT deflection within 2 percent of 3-D elasticity (error)',0,eR('Z4'),0.02,sprintf('FSDT %.1f %%',100*eF('Z4')));
rows(end+1,:) = rec('AP5 GATE sandwich a/h = 10: closed-form RZT top-face stress within 5 percent of 3-D elasticity (error)',0,eR('S1'),0.05,sprintf('FSDT %.1f %%',100*eF('S1')));
rows(end+1,:) = rec('AP6 thin sandwich a/h = 100: RZT and elasticity agree (error)',0,eR('Z8'),0.005,'no zigzag effect left');
rows(end+1,:) = rec('AP7 cross-ply [0/90/0] a/h = 10: RZT deflection error below the FSDT error (1 = yes)',1,double(eR('P2') < eF('P2')),0,sprintf('RZT %.1f %%, FSDT %.1f %%',100*eR('P2'),100*eF('P2')));
ws = struct();
ws.LH = LH;
ws.PZ = PZ;
ws.RH = RH;
ws.RZ = RZ;
end
