function o = rpEnvironment(R,H)
% Module: report (private)  |  used by: buildReport
% report block: hygrothermal environment (state, gradient and diffusion in rpEnvExtra, degradation) and expansion coefficients
o = {'--- HYGROTHERMAL ENVIRONMENT ------------------------------------'};
if H.on
    o{end+1} = sprintf('  ON:  service T = %.1f C,  stress-free Tsf = %.1f C,  dT = %+.1f K',H.T,H.Tsf,H.dT);
    o{end+1} = sprintf('       moisture M = %.2f %% mass',H.Mc);
    o = [o rpEnvExtra(H)];
    if H.degrade
        o{end+1} = '       matrix-dominated property degradation ON (Chamis, per-material Tg0, see materials)';
    else
        o{end+1} = '       property degradation: OFF (nominal stiffness/strength used)';
    end
    if H.aboveTg
        o{end+1} = '       *** WARNING: service temperature >= wet glass transition temperature ***';
    end
    o{end+1} = sprintf('  Free hygrothermal mid-plane strain eps0_H = [%10.3e %10.3e %10.3e]',R.eps0h);
    o{end+1} = sprintf('  Free hygrothermal curvature     kappa_H   = [%10.3e %10.3e %10.3e] 1/mm',R.kaph);
else
    o{end+1} = '  OFF: dry, nominal properties, no thermal or moisture strains.';
end
o{end+1} = '  Laminate coefficients of thermal expansion (free, per K):';
o{end+1} = sprintf('     alpha_x = %9.3f   alpha_y = %9.3f   alpha_xy = %9.3f   [1e-6/K]',1e6*R.alphaLam);
o{end+1} = sprintf('     thermal curvature per K = [%10.3e %10.3e %10.3e] 1/(mm.K)',R.kapT);
o{end+1} = '  Laminate coefficients of moisture expansion (per unit mass fraction):';
o{end+1} = sprintf('     beta_x  = %9.4f   beta_y  = %9.4f   beta_xy  = %9.4f   [-]',R.betaLam);
o{end+1} = sprintf('     moisture curvature      = [%10.3e %10.3e %10.3e] 1/mm',R.kapC);
o{end+1} = '';
end
