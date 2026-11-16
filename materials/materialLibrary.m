function lib = materialLibrary(userFile)
% Module: materials (public)  |  used by: <GUI>
% userFile (optional): the user library, a CSV written by exportMaterialCSV (roadmap F4); its materials are appended in the category
% 'User library' with their source as notes. Default: appdata 'cltUserLibrary' if set, else <prefdir>/CLT_Analyzer_user_materials.csv;
% '' = built-in library only.
if nargin < 1, userFile = getappdata(0,'cltUserLibrary'); if isempty(userFile), userFile = fullfile(prefdir,'CLT_Analyzer_user_materials.csv'); end, end
m = matNames();
cF = 'Carbon/epoxy UD';        cW = 'Carbon/epoxy fabric';
cH = 'Carbon high-temp / thermoplastic';
cG = 'Glass';                  cA = 'Aramid';
cB = 'Boron';                  cN = 'Natural fibre';
cM = 'Metals (isotropic)';     cX = 'Hybrid / GLARE ply';
cC = 'Core (sandwich)';         cAd = 'Adhesive film';
lib = {
% category name   E1     E2     G12    nu12  Xt    Xc    Yt    Yc    S     a1      a2    b1   b2    Tg0  rho  Zt  ILSS  GIc  GIIc  G13  G23  notes  Ez  cell
% Ez [GPa] through-thickness modulus of a sandwich core, 0 = ordinary ply. cell [mm] honeycomb cell size, 0 = solid core.
% Columns 27, 28 (added below): Ramberg-Osgood shear K [MPa], n (Soden 1998 fit where measured, else 0 = linear).
% G13, G23 [GPa] transverse shear moduli. Metals: G13 = G23 = G12. Others: ESTIMATE G13 = G12, G23 = E2/2.8 (nu23 = 0.4) - replace with measured data.
cF, m.T300,   181,   10.3,  7.17,  0.28, 1500, 1500, 40,   246,  68,   -0.018, 24.3, 0,   0.6,  180, 1600, 50, 95, 200, 700, 7.17, 3.679, 'Daniel & Ishai textbook data (177 C-cure epoxy)', 0, 0;
cF, m.AS4,    126,   11,    6.6,   0.28, 1950, 1480, 48,   200,  79,   -0.9,   27,   0,   0.6,  200, 1580, 55, 100, 190, 650, 6.6, 3.929, 'Daniel & Ishai textbook data (177 C cure)', 0, 0;
cF, m.AS4W,   126,   11,    6.6,   0.28, 1950, 1480, 48,   200,  79,   -1,     26,   0,   0.6,  200, 1580, 48, 79, 220, 650, 6.6, 3.618, 'Soden, Hinton, Kaddour 1998 Table 1 (WWFE-I, Vf 0.60, nu23 0.4; stress-free temperature 177 C = analysis input H.Tsf); Zt, ILSS = S13, GIIc, G13, G23: Kaddour et al. 2013 Table 1 (WWFE-III); beta1, beta2, Tg0, rho as the Daniel & Ishai row', 0, 0;
cF, m.IM7,    171.4, 9.08,  5.29,  0.32, 2326, 1200, 62.3, 199.8,92.3, -0.3,   31,   0,   0.35, 200, 1570, 60, 105, 280, 790, 5.29, 3.243, 'Camanho et al. (Hexcel 8552); CTE/CME estimated', 0, 0;
cF, m.T700,   135,   9,     5,     0.30, 2200, 1400, 55,   200,  90,   -0.3,   30,   0,   0.35, 130, 1550, 55, 95, 250, 900, 5, 3.214, 'Typical 120-130 C-cure prepreg; check datasheet', 0, 0;
cF, m.T800,   160,   9,     5,     0.30, 2800, 1600, 60,   200,  95,   -0.4,   30,   0,   0.35, 180, 1560, 60, 100, 350, 1000, 5, 3.214, 'Typical intermediate-modulus prepreg values', 0, 0;
cF, m.M55J,   300,   6.5,   5,     0.30, 1700, 900,  30,   150,  60,   -1.1,   34,   0,   0.3,  150, 1650, 40, 70, 150, 500, 5, 2.321, 'Typical high-modulus carbon; near-zero CTE structures', 0, 0;
cW, m.CFab,   60,    60,    4.5,   0.05, 600,  550,  580,  520,  90,   2.5,    2.5,  0.25,0.25, 125, 1500, 45, 65, 400, 1100, 4.5, 21.43, 'Typical 3K plain weave; x = warp, y = weft', 0, 0;
cH, m.BMI,    165,   9,     5.2,   0.33, 2500, 1500, 65,   220,  100,  -0.3,   28,   0,   0.2,  270, 1580, 60, 100, 200, 700, 5.2, 3.214, 'Typical high-temperature BMI prepreg', 0, 0;
cH, m.PEEK,   134,   8.9,   5.1,   0.28, 2130, 1100, 80,   200,  160,  -0.4,   30,   0,   0.05, 143, 1600, 80, 105, 1700, 2500, 5.1, 3.179, 'Typical APC-2/AS4; Tg 143 C, low moisture uptake', 0, 0;
cH, m.PPS,    125,   8.5,   4.5,   0.32, 1800, 1000, 60,   170,  80,   0,      32,   0,   0.05, 90, 1570, 60, 85, 1000, 1800, 4.5, 3.036, 'Typical carbon/PPS; Tg approx. 90 C', 0, 0;
cG, m.Egl,    38.6,  8.27,  4.14,  0.26, 1062, 610,  31,   118,  72,   8.6,    22.1, 0,   0.3,  125, 1900, 40, 70, 300, 1000, 4.14, 2.954, 'Daniel & Ishai textbook data', 0, 0;
cG, m.Sgl,    55,    16,    7.6,   0.28, 1620, 690,  40,   140,  80,   6.3,    20,   0,   0.3,  125, 1990, 45, 80, 350, 1100, 7.6, 5.714, 'Typical S2-glass/epoxy', 0, 0;
cG, m.EglPol, 35,    8,     3.5,   0.28, 800,  500,  30,   100,  50,   7,      30,   0,   0.4,  90, 1800, 25, 35, 700, 1400, 3.5, 2.857, 'Typical room-temperature cured polyester', 0, 0;
cG, m.EglVE,  38,    8.5,   3.8,   0.28, 900,  550,  32,   110,  55,   7,      28,   0,   0.35, 110, 1800, 28, 45, 600, 1400, 3.8, 3.036, 'Typical vinylester UD', 0, 0;
cG, m.GFab,   24,    24,    4.5,   0.12, 400,  380,  400,  380,  70,   12,     12,   0.2, 0.2,  125, 1800, 35, 55, 600, 1500, 4.5, 8.571, 'Typical plain-weave glass/epoxy', 0, 0;
cG, m.WR,     18,    18,    3.0,   0.15, 260,  230,  260,  230,  60,   14,     14,   0.3, 0.3,  90, 1700, 25, 35, 800, 1600, 3.0, 6.429, 'Typical woven roving/polyester (marine)', 0, 0;
cG, m.CSM,    8,     8,     3.0,   0.33, 100,  150,  100,  150,  70,   25,     25,   0.5, 0.5,  90, 1500, 20, 30, 1000, 2000, 3.0, 2.857, 'Chopped strand mat polyester (quasi-isotropic ply)', 0, 0;
cA, m.K49,    76,    5.5,   2.3,   0.34, 1400, 235,  12,   53,   34,   -4,     58,   0,   0.6,  125, 1380, 25, 60, 200, 700, 2.3, 1.964, 'Jones, Mechanics of Composite Materials', 0, 0;
cA, m.KFab,   28,    28,    3.0,   0.08, 480,  150,  460,  140,  55,   -1,     -1,   0.4, 0.4,  125, 1300, 30, 45, 400, 1000, 3.0, 10, 'Typical aramid plain weave; weak in compression', 0, 0;
cB, m.B,      204,   18.5,  5.59,  0.23, 1260, 2500, 61,   202,  67,   6.1,    30.3, 0,   0.3,  125, 2000, 55, 90, 150, 600, 5.59, 6.607, 'Jones, Mechanics of Composite Materials', 0, 0;
cN, m.Flax,   30,    4,     2.5,   0.30, 300,  150,  15,   60,   30,   5,      50,   0.1, 0.8,  100, 1250, 15, 25, 250, 700, 2.5, 1.429, 'Typical; large scatter, high moisture sensitivity', 0, 0;
cM, m.Al2024, 72.4,  72.4,  27.2,  0.33, 345,  345,  345,  345,  200,  22.9,   22.9, 0,   0,    0, 2780, 60, 45, 1200, 2500, 27.2, 27.2, 'Isotropic; strengths = yield, S = yield/sqrt(3); Tsai-Wu F12* = -0.5 is von Mises', 0, 0;
cM, m.Al7075, 71.7,  71.7,  27.0,  0.33, 503,  503,  503,  503,  290,  23.4,   23.4, 0,   0,    0, 2810, 60, 45, 1200, 2500, 27.0, 27.0, 'Isotropic; yield strength', 0, 0;
cM, m.Ti,     114,   114,   42.5,  0.34, 880,  880,  880,  880,  508,  8.6,    8.6,  0,   0,    0, 4430, 60, 45, 1200, 2500, 42.5, 42.5, 'Isotropic; yield strength', 0, 0;
cM, m.St4130, 205,   205,   80,    0.29, 460,  460,  460,  460,  265,  11.5,   11.5, 0,   0,    0, 7850, 60, 45, 1200, 2500, 80, 80, 'Isotropic; yield strength', 0, 0;
cM, m.SS304,  193,   193,   74,    0.29, 215,  215,  215,  215,  124,  17.3,   17.3, 0,   0,    0, 8000, 60, 45, 1200, 2500, 74, 74, 'Isotropic; annealed yield strength', 0, 0;
cX, m.Glare,  48.9,  5.5,   5.5,   0.33, 1700, 600,  35,   120,  70,   6.1,    26,   0,   0.2,  110, 1950, 45, 60, 800, 1800, 5.5, 1.964, 'Typical S2-glass/FM94 prepreg used in GLARE', 0, 0;
% Core rows: Xc, Yc = compressive and Xt, Yt, Zt = tensile strength perpendicular to the plane, S = ILSS = shear strength, G13, G23 = shear moduli from the data sheets, nominal values.
% GIc, GIIc are placeholders (not in the data sheets), they only matter for the energy delamination criterion.
cC, m.H60,    0.075, 0.075, 0.020, 0.40, 1.8, 0.9, 1.8, 0.9, 0.76, 40, 40, 0, 0, 0, 60,  1.8, 0.76, 500, 1000, 0.020, 0.020, 'Diab Divinycell H data sheet rev19 (2020), nominal; GIc/GIIc placeholders', 0.070, 0;
cC, m.H100,   0.130, 0.130, 0.035, 0.40, 3.5, 2.0, 3.5, 2.0, 1.6,  40, 40, 0, 0, 0, 100, 3.5, 1.6,  500, 1000, 0.035, 0.035, 'Diab Divinycell H data sheet rev19 (2020), nominal; GIc/GIIc placeholders', 0.135, 0;
cC, m.H200,   0.250, 0.250, 0.073, 0.40, 7.1, 5.4, 7.1, 5.4, 3.5,  40, 40, 0, 0, 0, 200, 7.1, 3.5,  500, 1000, 0.073, 0.073, 'Diab Divinycell H data sheet rev19 (2020), nominal; GIc/GIIc placeholders', 0.310, 0;
cC, m.R71,    0.105, 0.105, 0.042, 0.30, 2.2, 1.7, 2.2, 1.7, 1.3,  40, 40, 0, 0, 0, 75,  2.2, 1.3,  500, 1000, 0.042, 0.042, 'Evonik Rohacell WF product information (2011), typical; nu, CTE and GIc/GIIc ESTIMATED', 0.105, 0;
cC, m.R110,   0.180, 0.180, 0.070, 0.30, 3.7, 3.6, 3.7, 3.6, 2.4,  40, 40, 0, 0, 0, 110, 3.7, 2.4,  500, 1000, 0.070, 0.070, 'Evonik Rohacell WF product information (2011), typical; nu, CTE and GIc/GIIc ESTIMATED', 0.180, 0;
cC, m.Nomex,  0.001, 0.001, 0.0004,0.30, 0.5, 2.24,0.5, 2.24,0.69, 35, 35, 0, 0, 0, 48,  2.24,0.69, 500, 1000, 0.0414,0.0241,'Hexcel HexWeb HRH-10 1/8-3.0 data sheet, typical: stabilised compression, G13 L, G23 W, S = W (weaker). In-plane values, Xt, Zt, CTE, GIc/GIIc ESTIMATED', 0.138, 3.175;
cC, m.Balsa,  0.100, 0.100, 0.010, 0.30, 13.2,12.9,13.2,12.9,3.0,  3,  3,  0, 0, 0, 153, 13.2,3.0,  500, 1000, 0.160, 0.160, 'BALTEK SB.100 data sheet (07.2011), typical, end grain. In-plane values, nu, CTE, GIc/GIIc ESTIMATED', 4.005, 0;
cC, m.T92,    0.110, 0.110, 0.023, 0.30, 2.3, 1.75,2.3, 1.75,0.9,  40, 40, 0, 0, 0, 100, 2.3, 0.9,  500, 1000, 0.023, 0.023, 'AIREX T92.100 PET foam data sheet (01.2020), average values, parallel shear; nu, CTE and GIc/GIIc ESTIMATED', 0.090, 0;
cAd, m.AF163,  1.110, 1.110, 0.414, 0.34, 48,  48,  48,  48,  47.9, 40, 40, 0, 0, 0, 1215,48,  47.9, 500, 1000, 0.414, 0.414, '3M AF 163-2 data sheet, 75 F: free film tension, thick adherend shear. Xc = Xt, CTE, GIc/GIIc ESTIMATED; rho from 0.060 lb/ft2 at 9.5 mil. An ordinary layer, about 0.24 mm', 0, 0;
};
ro = shearLawData(lib(:,2)); ro(isnan(ro)) = 0;                        % columns 27, 28: shear K [MPa], n (Ramberg-Osgood, roadmap E8); 0 = linear
lib(:,27:28) = num2cell(ro);
% columns 29, 30: Puck inclination parameters p+, p- (roadmap X56): typical values of Puck, Kopp, Knops 2002 Table 1 for unidirectional plies
% with a thermosetting matrix (carbon 0.35 / 0.30, glass 0.30 / 0.25); 0 = none (fabrics, mats, thermoplastics, other fibres, metals, cores)
pk = zeros(size(lib,1),2); cP = ismember(lib(:,2),{m.T300,m.AS4,m.AS4W,m.IM7,m.T700,m.T800,m.M55J,m.BMI}); gP = ismember(lib(:,2),{m.Egl,m.Sgl,m.EglPol,m.EglVE});
pk(cP,1) = 0.35; pk(cP,2) = 0.30; pk(gP,1) = 0.30; pk(gP,2) = 0.25; lib(:,29:30) = num2cell(pk);
lib = inSituColumns(lib,m);                                           % columns 31, 32: shear beta, in-situ flag (sources only; roadmap X56)
ty = contains(lib(:,2),'(typical)'); lib(ty,24) = strcat({'typical, unsourced; '},lib(ty,24));   % roadmap X68: the name rule marks every typical row
if ~isempty(userFile) && isfile(userFile)
    [ru,su] = importMaterialCSV(userFile);
    col = [materialSchema().lib];                                       % library column of each table value
    for k = 1:size(ru,1)
        sk = su.source(strcmp(su.material,ru{k,1}) & ~cellfun(@isempty,su.source)); if isempty(sk), sk = {'user library'}; end
        r = cell(1,size(lib,2)); r(1:2) = [{'User library'} ru(k,1)]; r(col) = ru(k,2:end); r(24) = sk(1);
        lib(end+1,:) = r; %#ok<AGROW>
    end
end
end
