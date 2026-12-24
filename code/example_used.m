%% MHW days in two complete years
time=datenum(1999,1,1):datenum(2000,12,31);
surface=nan(1,numel(time));
bottom=surface;
surface(363:367)=[1 2 3 2 1];
bottom(365:370)=[1 2 3 4 3 2];
bottom(501:505)=2;

%% Two bottom events, one spanning New Year
[m,a,t]=mean_and_trend(bottom,time);
[days,fraction,R,missed]=mhw_overlap(surface,bottom);
disp(m)
disp(days)
assert(isequal(m,[1 3 5.5 12.5 5.5]))
assert(isequal(a(:,:,1),[1 2]) && isequal(a(:,:,5),[1 10]))
assert(isequal(a(:,:,3),[6 5.5]) && all(isnan(t)))
assert(isequal(days,[2 8 3 5 3]) && R==8/5 && missed==8/11)
assert(abs(sum(fraction(1:3))-100)<1e-10)
[~,~,r,f]=mhw_overlap(nan(size(surface)),bottom);
assert(isnan(r) && f==1)

%% Linear trend with one missing year and a constant series
r=annual_linear_trend([2 NaN 6 8; 0 0 0 0],1999:2002);
assert(isequal(r.n_years,[3;4]))
assert(abs(r.slope(1)-2)<1e-12 && r.p(1)<.05)
assert(r.slope(2)==0 && r.p(2)==1)
