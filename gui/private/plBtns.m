function plBtns(fig,g,spec)
% PLBTNS  a row of plate buttons in a new grid inside g; spec rows: text, Tag, plateAction name.
% Module: gui (private)  |  used by: plateTabShape, plateTabSupports, plateTabLoads
b = uigridlayout(g,[1 size(spec,1)]); b.Padding = [0 0 0 0];
for k = 1:size(spec,1), uibutton(b,'Text',spec{k,1},'Tag',spec{k,2},'ButtonPushedFcn',guarded(fig,@() plateAction(fig,spec{k,3}))); end
end
