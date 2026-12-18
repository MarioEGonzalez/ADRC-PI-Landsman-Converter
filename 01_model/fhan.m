function out = fhan(v1,v2,ro,ho)
d = ho*ho*ro;
ao = ho*v2;
y = v1 + ao;
a1 = sqrt(d*(d + 8*abs(y)));
a2 = ao + sign(y)*(a1-d)/2;
sy = (sign(y+d) - sign(y-d))/2;
a = (ao + y - a2)*sy + a2;
sa = (sign(a+d) - sign(a-d))/2;
out = -ro*(a/d - sign(a))*sa - ro*sign(a);


