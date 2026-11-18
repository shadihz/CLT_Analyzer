function row = rec(name,expected,got,tol,note)
assert(isscalar(got) && isscalar(expected),'rec: check "%s" must give one number',name);
if expected == 0, err = abs(got); else, err = abs(got - expected)/abs(expected); end
row = {name,expected,got,err,tol,err <= tol,note};
end
