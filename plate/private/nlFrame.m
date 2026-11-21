function [asmF,strF] = nlFrame(a0,s0,T,TE)
% Module: plate (private)  |  used by: nlAssembler
% large deflection with constraints in edge frames (roadmap X80): plateNLSolve iterates on the frame DOF; the assembler a0 is wrapped
% to work in the frames (frameAsm) and the centre strains s0 get the global element DOF (element blocks TE of T)
asmF = @(U,m,A,s,a,e) frameAsm(a0,T,U,m,A,s,a,e);
strF = @(Ue,m) s0(reshape(pagemtimes(TE,reshape(Ue.',size(Ue,2),1,[])),size(Ue,2),[]).',m);
end
