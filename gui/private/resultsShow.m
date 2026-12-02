function resultsShow(fig)
% RESULTSSHOW  show the Results > Laminate page chosen in the page list; the free-edge page computes on opening.
% Module: gui (private)  |  used by: guiResultsLaminate
k = get(findall(fig,'Tag','v3ResPages'),'Value');
for j = 1:numel(get(findall(fig,'Tag','v3ResPages'),'Items')), set(findall(fig,'Tag',sprintf('v3Res%d',j)),'Visible',ternary(j == k,'on','off')); end
if k == 7 && ~getappdata(fig,'stale'), lamFreeEdge(fig); end
end
