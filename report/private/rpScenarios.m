function o = rpScenarios(R,L)
% Module: report (private)  |  used by: buildReport
% report block: failure scenarios of the mechanism-based criterion (worst ply per mechanism; delamination in the plate analysis)
Fa = R.fail; mnm = mechNames();
o = {'--- FAILURE SCENARIOS (mechanisms, worst ply) ---------------------'};
for mm = [1 2 3 4 5 7]
    if Fa.mechOn(mm)
        [mx,pk] = max(Fa.mechPly(:,mm));
        o{end+1} = sprintf(' %-32s max FI = %7.3f  (ply %d, %g deg)  %s',mnm{mm},mx,pk,L.th(pk),ternary(mx>=1,'FAILED','safe')); %#ok<AGROW>
    else
        o{end+1} = sprintf(' %-32s off',mnm{mm}); %#ok<AGROW>
    end
end
o = [o {' Delamination is evaluated in the plate analysis (needs interlaminar stresses).', ''}];
end
