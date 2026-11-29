function editCell(t,r,c,val)
% EDITCELL  set one cell of a uitable and run its CellEditCallback as a user edit would (GUI tests).
% Module: validation (private)  |  used by: runGuiTest, runGuiTestV3
d = t.Data; p = d{r,c}; d{r,c} = val; t.Data = d; t.CellEditCallback(t,struct('Indices',[r c],'PreviousData',p,'NewData',val)); drawnow;
end
