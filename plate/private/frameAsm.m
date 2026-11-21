function [f,K] = frameAsm(a0,T,U,m,A,s,a,e)
% Module: plate (private)  |  used by: nlFrame
% internal force and tangent in the edge frames (roadmap X80): U are the frame DOF (global = T U); f = T' fint(T U), K = T' KT T
if nargout < 2, f = T'*a0(T*U,m,A,s,a,e); return; end
[f,K] = a0(T*U,m,A,s,a,e); f = T'*f; K = T'*K*T;
end
