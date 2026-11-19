function it = evPlate(ctx,h,hasCore,isRz)
% Module: failure (private)  |  used by: resultEvidence
% evidence rows for a plate result: thickness range of the plate theory (laminates only; sandwich in evSandwichPlate), large deflection, nonlinear in-plane shear
it = cell(0,2); S = min(ctx.a,ctx.b)/h;
if ~hasCore
    if S < 10 && isRz, it(end+1,:) = {'CHECKED',sprintf('Plate is thick (shorter side / h = %.1f), refined zigzag theory: 2 to 3 percent off the 3-D solution at side / h = 4 to 10 in the benchmarks (closed form; first-order shear theory 11 to 16).',S)};
    elseif S < 10, it(end+1,:) = {'NOT VALIDATED',sprintf('Plate is thick (shorter side / h = %.1f): first-order shear theory was 11 to 16 percent off the 3-D solution at side / h = 4 to 10 in the benchmarks.',S)};
    else, it(end+1,:) = {'CHECKED',sprintf('Plate deflection and in-plane stress: 3-D solutions (Pagano, Zenkour), error under 1 percent above side / h = 50, about 5 percent at 20 (here %.0f).',S)};
    end
end
lg = isfield(ctx,'large') && ctx.large;
if lg, it(end+1,:) = {'CHECKED','Large deflection: exact strip solution only; no plate tests.'}; end
both = {'',' With large deflection (roadmap X43, consistent tangent): equal to the laminate solution in uniform states and to an independent beam-column strip (DP1-DP6); no published plate case yet (ROADMAP X79).'};
if isfield(ctx,'nlshear') && ctx.nlshear, it(end+1,:) = {'CHECKED',['Nonlinear in-plane shear in the plate (option 7, secant moduli per element, roadmap E9): equal to the laminate solution in uniform states and to an integrated strip (BI1-BI8); the law itself from tests (Soden 1998, Hahn 1973). Proportional loading assumed; natural frequencies and buckling use the initial stiffness.' both{1 + lg}]}; end
end
