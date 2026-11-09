function o = rpProgressive(R,L,M,ro)
% Module: report (private)  |  used by: buildReport
% report block: progressive damage (ply discount) for Tsai-Wu and Hashin, with the Hashin event list
Fa = R.fail;
o = {'--- PROGRESSIVE DAMAGE (ply discount, loads scaled together) ------', ' Criterion     first ply      knee    ultimate   (factors on the applied load)'};
Fp = defaultFail(); Fp.f12 = Fa.f12;
for c = [4 5]
    Pd = progressiveFailure(M,L,R.loads,R.H,Fp,c,struct('ro',ro));
    o{end+1} = sprintf(' %-12s %9.3f %9.3f %11.3f',Fa.names{c},Pd.fpf,Pd.knee,Pd.ult); %#ok<AGROW>
end
o{end+1} = ' Hashin case, in order: load factor, ply, state, stiffness left along the load path:';
stN = {'cracked','broken'};
for k = 1:size(Pd.events,1)
    o{end+1} = sprintf('   %9.3f  L%-2d %-8s %6.3f',Pd.events(k,1),Pd.events(k,2),stN{Pd.events(k,3)},Pd.events(k,4)); %#ok<AGROW>
end
o{end+1} = [' Cracked: E2, G12 x 0.01. Broken: E1, E2, G12 x 0.01. ' ternary(isempty(ro),'Linear between failures','Nonlinear in-plane shear of the intact plies (Ramberg-Osgood) between failures') '; see the trust notes below.'];
o{end+1} = '';
end
