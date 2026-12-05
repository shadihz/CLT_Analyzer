function L = studyLists()
% STUDYLISTS  the fixed lists of Analysis > Studies: the four questions with their methods (the old GUI's study kinds) and the function of each, the inputs
% each method shows (blocks), the swept parameters and the results (as in the old Studies tab).
% Module: gui (private)  |  used by: guiStudies, studyView, studyEdit, modelStudy
L.questions = {'How does a result change with one input?','Which inputs matter?', ...
    'How likely is failure, with scatter in the inputs?','What design values do my test data give?'};
doe = strcat('Design of experiments (',{'2-level factorial','3-level factorial','central composite','Box-Behnken'},')');
L.kinds = {{'Parameter sweep'},[{'Sensitivity (one at a time)'} doe], ...
    {'Monte Carlo','Monte Carlo (plate)','Reliability (FORM / SORM)','Reliability (plate)'}, ...
    {'Basis values from test data','Basis values (batches, environments)'}};
L.fns = {{'studySweep'},[{'studySens'} repmat({'studyDoe'},1,4)],{'studyMC','studyPlateMC','studyRel','studyRel'},{'studyBasis','studyPooled'}};   % one per method
L.blocks = {{'v3SdBlkSweep','v3SdBlkOut'},{'v3SdBlkOut','v3SdBlkRv'},{'v3SdBlkOut','v3SdBlkRv','v3SdBlkMc'},{'v3SdBlkData'}};
L.pars = {'Ply angle (group)','Ply thickness','Material property','Load component','Temperature','Moisture'};
L.outs = {{'Ex [MPa]','Ey [MPa]','Gxy [MPa]','nuxy','first-ply failure (load factor)','ultimate (load factor)'},{'Ex','Ey','Gxy','nuxy','fpf','ult'}};
end
