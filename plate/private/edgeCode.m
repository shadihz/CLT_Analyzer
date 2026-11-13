function t = edgeCode(d)
% Module: plate (private)  |  used by: cornerAttract
% edge type of the DOF flags d = [u v w bx by] for the corner exponents: 'C' clamped (w and both rotations), 'S' hard simply
% supported (w and one rotation), 'U' any other (soft support, in-plane only)
t = 'U';
if d(3) && d(4) && d(5), t = 'C'; elseif d(3) && xor(d(4),d(5)), t = 'S'; end
end
