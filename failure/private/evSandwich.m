function it = evSandwich(R,L,ctx,ic,isPl,isRz)
% Module: failure (private)  |  used by: resultEvidence
% evidence rows for a sandwich (core plies ic): core layout and material, plate range (evSandwichPlate), biaxial wrinkling, indentation
Me = R.Me; it = cell(0,2);
m = L.mat(ic(1)); isFoam = Me.cell(m) == 0 && Me.Ez(m) <= 2*Me.E1(m);
if any(diff(ic(:)) > 1), it(end+1,:) = {'NOT VALIDATED','Several cores: no data for this layout; the check treats each core separately.'}; end
if ~isFoam, it(end+1,:) = {'NOT VALIDATED',sprintf('Core %s is not a solid foam: the sandwich failure modes were tested on PVC foam and cork only, not on honeycomb or balsa.',Me.name{m})};
else, it(end+1,:) = {'TESTED','Sandwich core shear and face failure: 28 beams (Steeves and Fleck, glass faces on PVC foam), wrinkling 9 panels (Fagerberg, carbon faces on PVC foam). Other materials are extrapolation.'}; end
if isPl, it = [it; evSandwichPlate(L,ctx,ic,R.h,isRz)]; end
if isfield(ctx,'biaxial') && ctx.biaxial, it(end+1,:) = {'NOT VALIDATED','Wrinkling under biaxial or shear load: tests only up to Ny/Nx = 0.3 on one face (values read from a figure); the no-knock-down mode was about 30 percent too high there, Hoff stayed safe.'}; end
if isfield(ctx,'contact') && ctx.contact > 0, it(end+1,:) = {'NOT VALIDATED','Indentation on a plate: a beam formula used outside its setting; tested on roller-loaded beams only.'}; end
end
