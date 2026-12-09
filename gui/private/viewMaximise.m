function viewMaximise(fig)
% VIEWMAXIMISE  View > Maximise window (old GUI fitWindow): the window state, else the screen size.
% Module: gui (private)  |  used by: shellMenus
try
    fig.WindowState = 'maximized';
catch
    s = get(groot,'ScreenSize'); fig.Position = [1 1 s(3) s(4) - 40];
end
end
