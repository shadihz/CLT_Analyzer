function col = consColor(ty)
% Module: gui_helpers (public)  |  used by: <GUI>
if startsWith(ty,'Simply'),       col = [0 0.45 0.9];
elseif startsWith(ty,'Pinned'),   col = [0 0.65 0.85];
elseif startsWith(ty,'Clamped'),  col = [0.85 0 0];
elseif startsWith(ty,'Fixed'),    col = [0 0 0];
elseif startsWith(ty,'Symmetry'), col = [0 0.6 0.2];
elseif startsWith(ty,'Roller'),   col = [0.8 0 0.8];
elseif startsWith(ty,'In-plane'), col = [0.5 0.25 0.8];
elseif startsWith(ty,'Free'),     col = [0.65 0.65 0.65];
else,                             col = [0.9 0.5 0];
end
end
