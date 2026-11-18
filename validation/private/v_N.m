function [rows,ws] = v_N(rows)
% N. GUI helpers
mg = mergeStruct(struct('a',1,'b',2),struct('b',3,'c',4));
rows(end+1,:) = rec('N1 mergeStruct: later fields overwrite, others are kept (a + b + c)',1 + 3 + 4,mg.a + mg.b + mg.c,0,'GUI plate-input assembly');
ws = struct();
end
