function H = defaultEnv()
% DEFAULTENV  environment struct: dry, room temperature, no thermal/moisture effects.
%   Set H.on = true and fill T, Tsf [C], Mc [% mass], degrade to include hygrothermal effects.
% Module: core (public)
H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false);
end
