function S = materialSchema()
% MATERIALSCHEMA  the one definition of the material properties (ub-mode review finding 1): order of the material table columns
% (after the name), CSV property names and units, struct fields, library columns.
%   S: struct array, one element per property, fields
%     prop      struct field of a material set M and the CSV property name
%     header    material table column header
%     width     material table column width [px]
%     unit      table unit (written by exportMaterialCSV)
%     cls       unit class for importMaterialCSV / unitFactor
%     toStruct  factor from the table unit to the unit inside M (1e-6/K -> 1/K, J/m2 -> N/mm)
%     def       value of a new blank material
%     required  importMaterialCSV refuses a material without it
%     lib       column of the property in a materialLibrary row (2 = name, 24 = notes)
%   A new property: one line here (and its use in the analysis); the table, library rows, CSV import / export follow.
% Module: materials (public)  |  used by: <GUI>, libraryMaterial, materialLibrary, importMaterialCSV, exportMaterialCSV, validation
d = {
% prop   header                         width unit      cls    toStruct def   required lib
'E1',    'E1 [GPa]',                    70, 'GPa',     'mod',  1,    100,  true,  3
'E2',    'E2 [GPa]',                    70, 'GPa',     'mod',  1,    10,   true,  4
'G12',   'G12 [GPa]',                   70, 'GPa',     'mod',  1,    5,    true,  5
'nu12',  'nu12',                        70, '',        'none', 1,    0.3,  true,  6
'Xt',    'Xt [MPa]',                    70, 'MPa',     'str',  1,    1000, true,  7
'Xc',    'Xc [MPa]',                    70, 'MPa',     'str',  1,    600,  true,  8
'Yt',    'Yt [MPa]',                    70, 'MPa',     'str',  1,    40,   true,  9
'Yc',    'Yc [MPa]',                    70, 'MPa',     'str',  1,    150,  true,  10
'S',     'S [MPa]',                     70, 'MPa',     'str',  1,    60,   true,  11
'a1',    'alpha1 [1e-6/K]',             70, '1e-6/K',  'cte',  1e-6, 0,    false, 12
'a2',    'alpha2 [1e-6/K]',             70, '1e-6/K',  'cte',  1e-6, 30,   false, 13
'b1',    'beta1 [-]',                   70, '',        'none', 1,    0,    false, 14
'b2',    'beta2 [-]',                   70, '',        'none', 1,    0.3,  false, 15
'Tg0',   'Tg0 [C] (0=none)',            90, 'C',       'temp', 1,    150,  false, 16
'rho',   'rho [kg/m3]',                 85, 'kg/m3',   'dens', 1,    1600, false, 17
'Zt',    'Zt [MPa]',                    70, 'MPa',     'str',  1,    40,   false, 18
'ILSS',  'ILSS [MPa]',                  75, 'MPa',     'str',  1,    60,   false, 19
'GIc',   'GIc [J/m2]',                  75, 'J/m2',    'ener', 1e-3, 200,  false, 20
'GIIc',  'GIIc [J/m2]',                 80, 'J/m2',    'ener', 1e-3, 700,  false, 21
'G13',   'G13 [GPa]',                   70, 'GPa',     'mod',  1,    5,    false, 22
'G23',   'G23 [GPa]',                   70, 'GPa',     'mod',  1,    3.6,  false, 23
'Ez',    'Ez core [GPa] (0 = ply)',     110, 'GPa',    'mod',  1,    0,    false, 25
'cell',  'Cell [mm] (0 = solid)',       100, 'mm',     'len',  1,    0,    false, 26
'K12',   'shear K [MPa] (0 = linear)',  110, 'MPa',    'str',  1,    0,    false, 27
'n12',   'shear n',                     60, '',        'none', 1,    0,    false, 28
'pp',    'Puck p+ (0 = none)',          110, '',       'none', 1,    0,    false, 29
'pm',    'Puck p- (0 = none)',          110, '',       'none', 1,    0,    false, 30
'beta12','shear beta [1e-8/MPa3] (0 = linear)', 150, '', 'none', 1e-8, 0, false, 31
'insitu','in-situ (1 = UD, measured GIc/GIIc)', 150, '', 'none', 1,    0, false, 32
};
S = cell2struct(d,{'prop','header','width','unit','cls','toStruct','def','required','lib'},2);
end
