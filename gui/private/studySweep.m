function r = studySweep(m,opt,oName,~)
% STUDYSWEEP  parametric sweep of one input (old GUI stSweep): result oName at the points from / to / n of the chosen parameter.
% Module: gui (private)  |  used by: modelStudy
s = m.study; e = m.res; tk = strsplit(strtrim(s.target)); num = str2double(tk);
switch s.par
    case 'Ply angle (group)', par = struct('kind','angle','plies',num); xl = sprintf('angle of plies %s [deg] (signs kept)',s.target);
    case 'Ply thickness',     par = struct('kind','thick','plies',num); xl = sprintf('thickness of plies %s [mm]',s.target);
    case 'Material property', par = struct('kind','mat','mat',num(1),'prop',tk{end}); xl = sprintf('material %s: %s',tk{1},tk{end});
    case 'Load component',    par = struct('kind','load','comp',num(1)); xl = sprintf('load component %s (1..6 = Nx Ny Nxy Mx My Mxy)',tk{1});
    case 'Temperature',       par = struct('kind','T'); xl = 'service temperature [C]';
    otherwise,                par = struct('kind','M'); xl = 'moisture [%]';
end
T = paramStudy(e.M,e.L,e.R.loads,e.H,e.F,par,linspace(s.from,s.to,s.n),opt);
r = struct('T',T,'data',{num2cell(T{:,:})},'colN',{T.Properties.VariableNames},'msg',sprintf('Study: %s at %d values of %s.',oName,height(T),xl), ...
    'plot',struct('x',T.value,'y',T.(s.out),'xl',xl,'yl',oName));
end
