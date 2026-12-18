function fe = fal(err,alfa,d)

if abs(err)<=d
    fe = err/d^(1-alfa);
else
    fe = (abs(err)^alfa)*sign(err);
end


