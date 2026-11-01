function c = angColor(th)
% Module: gui_helpers (public)  |  used by: <GUI>
% colour that depends on fibre angle (period 180 deg)
c = hsv2rgb([mod(th,180)/180*0.85, 0.5, 0.95]);
end
