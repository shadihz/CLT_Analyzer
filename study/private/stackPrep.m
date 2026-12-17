function p = stackPrep(M,mat,ang,t)
% Module: study (private)  |  used by: stackSearch
% per allowed ply angle of material row mat (roadmap X34): Qbar (3 x 3 x A, MPa), strain transform Te (eps_12 = Te eps_xy, as
% cltAnalyze) and the material stiffness Q; failCalc's material data (Me, mrow) from a one-ply analysis; ply thickness t
A = numel(ang); Qb = zeros(3,3,A); Te = Qb;
for k = 1:A
    R = cltAnalyze(M,makeLaminate(M,mat,ang(k),t),zeros(6,1),0,defaultEnv()); Qb(:,:,k) = R.Qb(:,:,1); c = cosd(ang(k)); z = sind(ang(k));
    Te(:,:,k) = [c^2, z^2, c*z; z^2, c^2, -c*z; -2*c*z, 2*c*z, c^2-z^2];
end
p = struct('ang',ang,'Qb',Qb,'Te',Te,'Q',R.Q(:,:,1),'Me',R.Me,'mrow',R.mrow(1),'t',t);
end
