function pos = figPos(w,h)
% Module: gui_helpers (public)  |  used by: <GUI>
% window position of size (w,h) centred on the screen and never larger than the screen
scr = get(groot,'ScreenSize'); w = min(w,round(0.94*scr(3))); h = min(h,round(0.86*scr(4)));
pos = [max(1,round((scr(3)-w)/2)) max(1,round((scr(4)-h)/2)) w h];
end
