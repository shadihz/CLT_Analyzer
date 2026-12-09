function g = loSig(m)
% LOSIG  the inputs a layup optimisation depends on (materials, loads, environment, failure settings, plate a and b; not the layers
% it designs nor its own settings): a shown optimisation is kept while these are unchanged (user decision, plan S6).
% Module: gui (private)  |  used by: modelLayupOpt, loKeep
g = {m.mats,m.loads,m.env,m.matHyg,m.fail,m.nlShear,m.plate.a,m.plate.b};
end
