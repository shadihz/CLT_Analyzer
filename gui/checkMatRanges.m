function checkMatRanges(Mt)
    % material values: shear law, positive moduli and strengths, admissible Poisson ratio (readInputs)
    % Module: gui (public)  |  used by: modelLaminate, the old GUI (readInputs); moved from CLT_Laminate_Analyzer in plan W2b S1
    if any(~isfinite([Mt.K12;Mt.n12])) || any(Mt.K12 < 0) || any(Mt.K12 > 0 & ~(Mt.n12 > 1))
        error('Shear law: K must be 0 (linear) or positive with n > 1.');
    end
    pos = [Mt.E1;Mt.E2;Mt.G12;Mt.G13;Mt.G23;Mt.Xt;Mt.Xc;Mt.Yt;Mt.Yc;Mt.S];
    allv = [pos;Mt.nu12;Mt.a1;Mt.a2;Mt.b1;Mt.b2;Mt.Tg0;Mt.rho;Mt.Zt;Mt.ILSS;Mt.GIc;Mt.GIIc];
    if any([~isfinite(allv); ~isfinite([Mt.Ez;Mt.cell]); [Mt.Ez;Mt.cell] < 0; pos <= 0; Mt.Tg0 < 0; Mt.rho < 0; [Mt.Zt;Mt.ILSS;Mt.GIc;Mt.GIIc] < 0])   % any invalid value
        error('Moduli and strengths must be positive numbers (use positive values for compressive strengths).');
    end
    if any(Mt.nu12.^2 .* Mt.E2 ./ Mt.E1 >= 1)
        error('Material is not admissible (nu12^2*E2/E1 must be < 1).');
    end
end
