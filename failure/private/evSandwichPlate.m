function it = evSandwichPlate(L,ctx,ic,h,isRz)
% Module: failure (private)  |  used by: evSandwich
% evidence rows for a sandwich plate: thickness range of the checks, stubby sandwich with thick faces
it = cell(0,2);
c = sum(L.t(ic)); fc = [1:ic(1)-1 ic(end)+1:numel(L.t)]; tf = sum(L.t(fc))/2;
S = min(ctx.a,ctx.b)/h;
if S >= 4 && isRz, it(end+1,:) = {'CHECKED',sprintf('Sandwich deflection and stresses, refined zigzag theory: 3-D solution, deflection 0.7 percent at side / h = 4, face stress 0.4 percent and core shear 1 percent at 10 (here %.1f).',S)};
elseif S >= 4, it(end+1,:) = {'CHECKED',sprintf('Sandwich deflection: 3-D solution, under 1 percent at side / h = 10 or more, 3.4 percent at 4 (here %.1f).',S)};
else, it(end+1,:) = {'NOT VALIDATED',sprintf('Very thick sandwich (side / h = %.1f): below the range of the checks.',S)}; end
if tf/c > 0.15 && min(ctx.a,ctx.b)/c <= 5, it(end+1,:) = {'NOT VALIDATED','Stubby sandwich with thick faces: the formulas failed on the closest test (beam H1, predicted 0.46 of the measured load).'}; end
end
