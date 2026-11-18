function Tn = blPeriod(PC,U0,T0,probe)
% period ratio T / T0 of the undamped large-deflection free vibration of the four-sided plate PC started from the displacement U0
% (groups BX, BZ): three linear periods, 80 steps each; the period from the zero crossings of w at the probe (linear interpolation)
Pt = PC; Pt.analysis = 'transient'; Pt.nlin = struct('on',true,'tol',1e-9,'maxit',30);
Pt.trans = struct('hist','none','td',0,'T',3*T0,'dt',T0/80,'zeta',0,'probe',probe); Pt.trans.U0 = U0; RT = plateSolveSkew(Pt);
w = RT.trans.wp; t = RT.trans.t; iz = find(w(1:end-1).*w(2:end) <= 0 & w(1:end-1) ~= 0);
tz = t(iz) - w(iz).*(t(iz + 1) - t(iz))./(w(iz + 1) - w(iz)); Tn = 2*mean(diff(tz))/T0;
end
