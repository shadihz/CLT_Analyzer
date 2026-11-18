function cons = blSS(a,b,type)
xy = [0 0 0 b; a 0 a b; 0 0 a 0; 0 b a b]; o = 'vvhh'; cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for k = 1:4, cons(end+1) = struct('x1',xy(k,1),'y1',xy(k,2),'x2',xy(k,3),'y2',xy(k,4),'dof',typeFlags(type,o(k)),'row',k); end %#ok<AGROW>
end
