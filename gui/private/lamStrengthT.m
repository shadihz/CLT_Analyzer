function lamStrengthT(ax,H,M,L,F,Ms,Tmax,critName)
% LAMSTRENGTHT  first-ply failure strength Nx / h in tension (solid) and compression (dashed) against T, one colour per moisture level.
% Module: gui (private)  |  used by: lamEnvironment
cla(ax); hold(ax,'on'); cols = lines(numel(Ms)); allv = []; Ts = linspace(-50,Tmax,14);
for q = 1:numel(Ms)
    tens = zeros(size(Ts)); comp = tens;
    for j = 1:numel(Ts)
        Hx = H; Hx.on = true; Hx.T = Ts(j); Hx.Mc = Ms(q);
        R1 = cltAnalyze(M,L,[1;0;0;0;0;0],0,Hx);
        [~,sp] = failCalc(R1.sigMm,R1.sigMh,R1.epsMm,R1.epsMh,R1.mrow,R1.Me,F,F.crit);
        [~,sn] = failCalc(-R1.sigMm,R1.sigMh,-R1.epsMm,R1.epsMh,R1.mrow,R1.Me,F,F.crit);
        tens(j) = min(sp)/R1.h; comp(j) = min(sn)/R1.h;
    end
    plot(ax,Ts,tens,'-','Color',cols(q,:),'LineWidth',1.8,'DisplayName',sprintf('M = %g %%',Ms(q)));
    plot(ax,Ts,comp,'--','Color',cols(q,:),'LineWidth',1.8,'HandleVisibility','off');
    allv = [allv tens comp]; %#ok<AGROW>
end
grid(ax,'on'); box(ax,'on'); styleLegend(ax,4); ylim(ax,anchoredLimits(allv,1));
xlabel(ax,'Temperature [C]   (solid: tension, dashed: compression)'); ylabel(ax,'First-ply failure strength Nx / h [MPa]');
title(ax,sprintf('Uniaxial strength vs T (%s)',critName)); hold(ax,'off');
end
