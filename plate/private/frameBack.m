function [nlinfo,fint] = frameBack(nlinfo,fint,T)
% Module: plate (private)  |  used by: quadSolve
% large deflection in edge frames (roadmap X80): the stored displacement history and the final internal force back to global axes
nlinfo.Uhist = cellfun(@(u) T*u,nlinfo.Uhist,'UniformOutput',false); fint = T*fint;
end
