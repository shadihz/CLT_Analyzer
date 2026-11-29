function loadExample(fig,k)
% LOADEXAMPLE  File > Load example k: the preset into the model, then analyse (the old GUI's loadExample).
% Module: gui (private)  |  used by: shellMenus
setappdata(fig,'model',modelExample(getappdata(fig,'model'),k)); setappdata(fig,'selL',[]);
refreshLaminate(fig);
end
