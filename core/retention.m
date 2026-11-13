function [f,Tgw] = retention(T,Mc,Tg0,Tref)
% Module: core (public)  |  used by: <GUI>, applyEnv
% Chamis hot/wet model: P/P0 = sqrt((Tgw - T)/(Tg0 - Tref)),  Tgw = (0.005 M^2 - 0.1 M + 1) Tg0
% Chamis states the Tgw equation in deg F (NASA N84-27832, 1984: Tgd 420 F, M 1 % -> Tgw 380 F, P/P0 0.56).
% The factor multiplies an absolute temperature, so the scale matters: Tgw is evaluated in deg F and returned
% in deg C (inputs and outputs stay in deg C). Dry (M = 0) results are unchanged; wet ones were unconservative
% when the equation was applied in deg C (independent check 2026-11-13, rows CS2).
% Tg0 <= Tref (e.g. 0 for metals): no degradation model applied.
if Mc < 0 || Mc > 10, error('retention:moisture','Moisture %g %% is outside 0 ... 10 %%: above 10 %% the Chamis parabola would raise Tg again.',Mc); end
if Tg0 <= Tref
    f = 1; Tgw = inf; return
end
Tgw = ((0.005*Mc^2 - 0.1*Mc + 1)*(1.8*Tg0 + 32) - 32)/1.8;     % deg F inside, deg C out
if T >= Tgw
    f = 0.02;                                   % above wet Tg: matrix practically gone
else
    f = min(1,sqrt((Tgw-T)/(Tg0-Tref)));
end
end
