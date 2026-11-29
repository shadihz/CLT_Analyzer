function scaleText(fig,sc)
% SCALETEXT  scale all text of the window by sc relative to the size each component was created with (View > Text size).
% Module: gui (private)  |  used by: guiShell, shellMenus
hs = findall(fig,'-property','FontSize');
for k = 1:numel(hs)
    try
        if ~isappdata(hs(k),'baseFS'), setappdata(hs(k),'baseFS',hs(k).FontSize); end
        hs(k).FontSize = max(6,round(getappdata(hs(k),'baseFS')*sc));
    catch
    end
end
end
