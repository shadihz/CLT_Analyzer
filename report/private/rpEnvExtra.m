function o = rpEnvExtra(H)
% Module: report (private)  |  used by: rpEnvironment
% report lines: steady temperature gradient through the thickness (roadmap E5) and Fick moisture diffusion (fickSolve, E5 stage B)
o = {};
if isfield(H,'dTz') && H.dTz ~= 0
    o{end+1} = sprintf('       through-thickness temperature: bottom %.1f C, top %.1f C; ply interfaces %s C (%s); degradation at the hottest face', ...
        H.T,H.T + H.dTz,strjoin(compose('%.1f',H.Tz(:)'),' '),ternary(isfield(H,'k3') && ~isempty(H.k3),'conductivities k3','equal conductivity'));
end
if isfield(H,'Mprof') && ~isempty(H.Mprof)
    P = H.Mprof; [~,im] = min(abs(P.z)); up = (P.MbarAll - P.MbarAll(1))/(P.Msat - P.MbarAll(1)); i50 = find(up >= 0.5,1);
    o{end+1} = sprintf('       moisture by diffusion: %.1f days, wet face(s) %s; laminate %.3f %% (saturated %.3f %%), wettest %.3f %%, mid-thickness %.3f %%; degradation at the wettest point', ...
        P.t(end)/86400,P.faces,P.Mbar(end),P.Msat,max(P.M(:,end)),P.M(im,end));
    o{end+1} = sprintf('       moisture M above = initial content; half of the uptake %s (Fick, checked against the exact solution of Shen and Springer 1976)', ...
        ternary(isempty(i50),'not reached yet',sprintf('after %.1f days',P.tAll(max(i50,1))/86400)));
end
end
