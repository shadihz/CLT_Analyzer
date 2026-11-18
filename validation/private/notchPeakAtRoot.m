function tf = notchPeakAtRoot(Res,Rec,root,rho)
[Nt,xr,yr] = plateRimStress(Res,Rec); [~,i] = max(Nt); tf = hypot(xr(i) - root(1),yr(i) - root(2)) < rho;
end
