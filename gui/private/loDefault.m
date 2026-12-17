function s = loDefault()
% LODEFAULT  the layup optimisation settings of a new model = the old GUI's start-up Layup optimisation tab; fields = the old model
% file's lo part (obj, plies, mat = material row, t, sf, contig, min10, outer, n090, share [%], mn, ang).
% Module: gui (private)  |  used by: modelNew, modelImportOld
s = struct('obj','both','plies','16','mat',1,'t',0.125,'sf',1,'contig',4,'min10',false,'outer',false,'n090',false,'share',0,'mn',10,'ang','0 45 90','feOn',false,'feK',10,'single',false,'balanced',false,'ddReal',false);
end
