function plateChanged(fig,m,tag)
% PLATECHANGED  a plate input changed (control or table tag): inputs made consistent (plateSync), the plate result dropped, the
% plate page and Results > Plate redrawn (old GUI onGeoChange + invalidatePlate).
% Module: gui (private)  |  used by: modelEdit, plateTableEdit, plateAction
m.plate = plateSync(m.plate,tag); m.res.plate = []; m.res.study = []; m = loKeep(m,m.res); setappdata(fig,'plQuery',{});
setappdata(fig,'model',m);
plateView(fig); studyResults(fig); loResults(fig);
setStatus(fig,'Model changed - press Solve.','info');
end
