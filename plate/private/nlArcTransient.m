function [fi,KT] = nlArcTransient(~,~) %#ok<STOUT>
% Module: plate (private)  |  used by: nlTransient
% internal force of a large-deflection transient that asked for the arc-length path (roadmap X91): refused at the first time step
error('plateSolve:arcTransient','The arc-length path is for the static large-deflection analysis: switch the transient analysis off or use load control (path ''load'').');
end
