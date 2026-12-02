function [rows,ws] = v_BP(rows)
% BP. the general meshes beyond the static analysis, as the GUI uses them (roadmap X58): natural frequencies and buckling through
% plateSolveSkew, plateSolveHole and plateSolveTri. Leissa 1973 (J. Sound Vib. 31, 257-293; supplied): lambda = omega a^2 sqrt(rho h / D)
% of square plates, nu = 0.3. Tolerances fixed before the first run.
a = 100; E = 1e4; nu = 0.3; rho = 2e-9; [ABD,As] = blIso(E,nu,1); D = E/(12*(1 - nu^2)); I = rho*[1 0 1/12]; z = zeros(0,6);
ss = blSS(a,a,'Simply supported (hard)'); ln = [1 0 0 1 0 0; 2 0 0 -1 0 0]; sq = [0 0; a 0; a a; 0 a];
P = struct('a',a,'b',a,'nx',8,'ny',8,'ABD',ABD,'As',As,'cons',ss,'press',zeros(0,5),'pts',zeros(0,7),'ipatch',z,'lines',z,'NM',zeros(6,1),'stab',false,'analysis','modal','nmodes',6,'I',I);
PS = P; PS.corners = sq; PS.map = [8 8]; B = {P,PS}; for k = 1:2, B{k}.analysis = 'buckle'; B{k}.stab = true; B{k}.lines = ln; B{k}.nmodes = 3; end
Rs = plateSolve(P); Rk = plateSolveSkew(PS); Rsb = plateSolve(B{1}); Rkb = plateSolveSkew(B{2});
rows(end+1,:) = rec('BP1 four-sided plate (a rectangle given by its corners, 8 x 8, 4-node): the six lowest natural frequencies and the three lowest buckling factors of plateSolveSkew equal those of plateSolve; the result carries the fields of the static path (largest difference / allowance 1e-9 and 1e-6; 2 if a field is missing)',0, ...
    max(max(abs(Rk.modal.f(:)./Rs.modal.f(:) - 1))/1e-9,max(abs(Rkb.buck.lambda(:)./Rsb.buck.lambda(:) - 1))/1e-6) + 2*~(Rk.quad && Rk.nx == 64 && isfield(Rk,'quality') && isfield(Rkb,'w') && numel(Rkb.sumReact) == 3),1, ...
    sprintf('f1 = %.2f Hz, lambda1 = %.4f N/mm',Rk.modal.f(1),Rkb.buck.lambda(1)));
cl = typeFlags('Clamped','h'); cC = ss; cC(3).dof = cl; cA = ss; for k = 1:2, cA(k).dof = typeFlags('Clamped','v'); cA(k+2).dof = cl; end
cs = {cC,ss(1:2),cA}; exL = [23.6463 9.6314 35.986]; gotL = zeros(1,3); P9 = PS; P9.order = 9; P9.map = [12 12]; P9.nmodes = 2;
for k = 1:3, P9.cons = cs{k}; Rl = plateSolveSkew(P9); gotL(k) = 2*pi*Rl.modal.f(1)*a^2*sqrt(rho/D); end
rows(end+1,:) = rec('BP2 Leissa 1973, thin square plate (a/h = 100, nu = 0.3), four-sided plate 12 x 12 nine-node: fundamental frequency parameter of SS-C-SS-SS (23.6463, exact), SS-F-SS-F (9.6314, exact) and C-C-C-C (35.986, upper bound) within 1 % (largest relative error)',0, ...
    max(abs(gotL./exL - 1)),0.01,sprintf('ours %s against %s',mat2str(round(gotL,3)),mat2str(exL)));
PT = P; PT.outline = sq; PT.tri = [a/16 1]; PT.cut = z; PT.nmodes = 3; RT = plateSolveTri(PT); mT = plateTriOutlineMesh(sq,z,PT.tri,zeros(0,2));
RD = plateEigQ(struct('mesh',mT,'ABD',ABD,'As',As,'cons',ss,'stab',false,'analysis','modal','I',I,'nmodes',3));
PTb = PT; PTb.analysis = 'buckle'; PTb.stab = true; PTb.lines = ln; RTb = plateSolveTri(PTb); fK = pi*sqrt(D/rho)/a^2; NK = 4*pi^2*D/a^2;
rows(end+1,:) = rec('BP3 free outline (square, h = a/16, MITC3+): plateSolveTri gives the frequencies of plateEigQ on the same mesh (1e-12), the fundamental frequency within 2 % of 2 pi^2 sqrt(D / rho h) / a^2 and the uniaxial buckling load within 3 % of 4 pi^2 D / a^2 (largest error / allowance; 2 if a field is missing)',0, ...
    max([max(abs(RT.modal.f(:)./RD.modal.f(:) - 1))/1e-12, abs(RT.modal.f(1)/fK - 1)/0.02, abs(RTb.buck.lambda(1)/NK - 1)/0.03]) + 2*~(RT.quad && RT.tri && RT.nx == mT.E && isfield(RTb,'w')),1, ...
    sprintf('f1 = %.2f Hz (classical %.2f), lambda1 = %.4f N/mm (classical %.4f)',RT.modal.f(1),fK,RTb.buck.lambda(1),NK));
PH = P; PH.a = 200; PH.b = 200; PH.cons = blSS(200,200,'Simply supported (hard)'); PH.cut = [2 100 100 25 0 0]; PH.map = [8 8 6 1]; PH.order = 9; PH.nmodes = 3;
RH = plateSolveHole(PH); RHd = plateEigQ(struct('mesh',plateQuad9(plateHoleMesh(200,200,100,100,25,8,8,6,1)),'ABD',ABD,'As',As,'cons',PH.cons,'stab',false,'analysis','modal','I',I,'nmodes',3));
PHb = PH; PHb.analysis = 'buckle'; PHb.stab = true; PHb.lines = ln; RHb = plateSolveHole(PHb);
rows(end+1,:) = rec('BP4 exact hole mesh (9-node O-grid, central hole): plateSolveHole gives the frequencies of plateEigQ on the same mesh, keeps the hole in the result, and returns a positive buckling factor with the static reference result (largest relative difference; 2 if a check fails)',0, ...
    max(abs(RH.modal.f(:)./RHd.modal.f(:) - 1)) + 2*~(isequal(RH.hole,[100 100 25]) && RHb.buck.lambda(1) > 0 && isfield(RHb,'w') && isequal(RHb.hole,[100 100 25])),1e-12, ...
    sprintf('f1 = %.2f Hz, lambda1 = %.4f N/mm',RH.modal.f(1),RHb.buck.lambda(1)));
okI = 0; PN = {rmfield(PS,'I'),rmfield(PT,'I'),rmfield(PH,'I')}; fN = {@plateSolveSkew,@plateSolveTri,@plateSolveHole};
for k = 1:3, try, fN{k}(PN{k}); catch ME, okI = okI + strcmp(ME.identifier,'plateEigQ:inertia'); end, end
rows(end+1,:) = rec('BP5 natural frequencies without the mass per area are refused on the four-sided plate, the free outline and the exact hole mesh with the message of plateEigQ (cases refused)',3,okI,0,'roadmap X58');
q0 = 1e-3; PC = PT; PC.analysis = 'static'; PC.stab = true; PC.press = [q0 0 0 a a]; PC.tri = [a/8 1]; PC.triOn = true; cv = plateHoleConvergence(PC,[1 2 4]); wK = 0.00406235*q0*a^4/D; gr = cv.nel(2:3)./cv.nel(1:2);
rows(end+1,:) = rec('BP6 convergence study on the free outline (plateHoleConvergence with P.triOn; h = a/8, a/16, a/32, MITC3+): the element count grows 3 to 5 times per level, max |w| on the finest mesh within 1 % of 0.004062 q a^4 / D, and the note names the triangle mesh (relative error; 2 if a check fails)',0, ...
    abs(cv.val(1,3)/wK - 1) + 2*~(all(gr > 3 & gr < 5) && contains(cv.note,'triangle') && all(cv.ny == 1) && isequal(cv.nx,cv.nel)),0.01,sprintf('elements %s, max |w| %s mm (thin plate %.5f)',mat2str(cv.nel),mat2str(cv.val(1,:),5),wK));
RS = plateSolveTri(setfield(PC,'tri',[a/16 1])); [~,~,SS] = plateErrorQ(struct('ABD',ABD),RS); Mex = 0.0479*q0*a^2; %#ok<SFLD>
pn = plateProbeQ(RS,SS.rN(:,4),'node',[a/2 a/2]); pe = plateProbeQ(RS,SS.r(:,4),'elem',[a/2 a/2]); pl = plateProbeQ(RS,SS.rN(:,4),'node',[0 a/2],[a a/2],21);
rows(end+1,:) = rec('BP7 smoothed stresses in the probe, as the GUI does it (plateSPR values interpolated inside the element; passed at once: no new solver code): bending moment Mx at the centre of the simply supported plate (triangles a/16) within 2 % of 0.0479 q a^2, and a line probe from edge to edge has a value at every point, the edges included (relative error; 2 if a point is missing)',0, ...
    abs(abs(pn.v)/Mex - 1) + 2*any(isnan(pl.v)),0.02,sprintf('smoothed %.4f, element value %.4f, thin plate %.4f N.mm/mm',abs(pn.v),abs(pe.v),Mex));
PV = PS; PV.analysis = 'static'; PV.stab = true; PV.press = PC.press; PV.quadOn = true; cq = plateHoleConvergence(PV,[1 2 4]); okV = 0;
PHs = PH; PHs.analysis = 'static'; PHs.press = [q0 0 0 200 200]; PHs.order = 4;
bad = {{PV,[1 2 3]},{PV,[1 2.5 6.25]},{PV,[0 0 0]},{setfield(PV,'map',[51 51]),[1 2 4]},{setfield(PC,'tri',[1.2 1]),[1 2 4]},{setfield(PHs,'map',[26 26 25 1]),[1 2 4]}}; %#ok<SFLD>
idV = [repmat({'plateHoleConvergence:mult'},1,3) repmat({'plateHoleConvergence:size'},1,3)];
for k = 1:6, try, plateHoleConvergence(bad{k}{:}); catch ME, okV = okV + strcmp(ME.identifier,idV{k}); end, end
rows(end+1,:) = rec('BP8 convergence study on the four-sided plate (8 x 8, 16 x 16, 32 x 32): the meshes and element counts are those, max |w| on the finest mesh within 1 % of the thin-plate value; refused: factors without a constant ratio, non-integer or zero factors, and a finest mesh above 40000 elements on the four-sided plate (51 x 51 base), the free outline (h = 1.2) and the hole mesh (relative error; 1 per failed check)',0, ...
    abs(cq.val(1,3)/wK - 1) + ~(isequal(cq.nx,[8 16 32]) && isequal(cq.ny,[8 16 32]) && isequal(cq.nel,[64 256 1024])) + (6 - okV),0.01,sprintf('max |w| %s mm, %d of 6 refused',mat2str(cq.val(1,:),5),okV));
% M1 (plan W2b S4b review): free vibration has no stabilisation springs on the general meshes either (the grid, plateStab, never
% had them); with the GUI default stab = true and supports that leave u, v free, the springs came out as the lowest 'in-plane' modes
f9 = @(Q,s) getfield(getfield(feval(Q{1},setfield(Q{2},'stab',s)),'modal'),'f'); %#ok<GFLD,SFLD>
PT9 = PT; PT9.nmodes = 6; PH9 = PH; PH9.nmodes = 6; Q9 = {{'plateSolveSkew',PS},{'plateSolveHole',PH9},{'plateSolveTri',PT9}}; d9 = zeros(1,3); t9 = '';
for k = 1:3, fOn = f9(Q9{k},true); fOff = f9(Q9{k},false); d9(k) = max(abs(fOn(:)./fOff(:) - 1)); t9 = sprintf('%s %s f1 %.4g / %.4g Hz;',t9,Q9{k}{1},fOn(1),fOff(1)); end
fG = f9({'plateSolve',P},true);
rows(end+1,:) = rec(['BP9 natural frequencies with in-plane stabilisation on (GUI default) equal those with it off on the four-sided plate, ' ...
    'the exact hole mesh and the free outline (simply supported, u and v free), and the four-sided rectangle equals the grid (largest relative difference)'],0, ...
    max([d9 max(abs(f9(Q9{1},true)./fG(:) - 1))]),1e-9,t9);
ws = struct();
end
