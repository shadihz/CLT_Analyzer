function e = mkEx(title,mats,ang,t,loads,env)
% Module: materials (private)  |  used by: exampleLibrary
% mats : one library name (all plies) or cell array with one name per ply
% env  : [hygrothermal_on  T[C]  Tsf[C]  moisture[%]  degrade_on]
e = struct('title',title,'mats',{mats},'ang',ang,'t',t,'loads',loads,'env',env);
end
