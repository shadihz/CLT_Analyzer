function goStep(fig,k)
% GOSTEP  show workflow step k: its page, the step button marked (bold, tinted) and the Next button's text.
% Module: gui (private)  |  used by: guiShell, shellWorkflow
nx = {'Next: loads','Next: analysis','Run: show results','Back to the layup'};
for j = 1:4
    b = findall(fig,'Tag',sprintf('v3Step%d',j)); on = j == k;
    b.FontWeight = ternary(on,'bold','normal'); b.BackgroundColor = ternary(on,[0.91 0.94 0.98],[0.96 0.96 0.96]);
    set(findall(fig,'Tag',sprintf('v3Page%d',j)),'Visible',ternary(on,'on','off'));
end
set(findall(fig,'Tag','v3Next'),'Text',nx{k});
setappdata(fig,'step',k);
end
