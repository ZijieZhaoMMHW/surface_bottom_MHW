function result = annual_linear_trend(values, years)
% One OLS regression per row, retaining the calendar positions of missing years.
years=double(years(:)'); values=double(values);
assert(size(values,2)==numel(years) && all(diff(years)>0));
assert(~any(isinf(values(:))));
valid=isfinite(values); n=sum(valid,2); x=years-years(1);
y=values; y(~valid)=0;
xbar=sum(valid.*x,2)./max(n,1); ybar=sum(y,2)./max(n,1);
dx=(x-xbar).*valid; dy=y-ybar; dy(~valid)=0;
low=values; low(~valid)=Inf; high=values; high(~valid)=-Inf;
constant=n>0 & min(low,[],2)==max(high,[],2);
dy(constant,:)=0;
sxx=sum(dx.^2,2); sxy=sum(dx.*dy,2); syy=sum(dy.^2,2);
testable=n>=3 & sxx>0;
slope=sxy./sxx; slope(~testable)=NaN;
residual=dy-slope.*dx; residual(~valid)=0;
sse=sum(residual.^2,2); df=n-2;
se=sqrt(sse./df./sxx); se(~testable)=NaN;
p=nan(size(n)); lower=p; upper=p; r2=p;
ordinary=testable & se>0;
t=slope(ordinary)./se(ordinary); d=df(ordinary);
p(ordinary)=betainc(d./(d+t.^2),d/2,0.5);
critical=sqrt(d.*(1./betaincinv(0.05,d/2,0.5)-1));
lower(ordinary)=slope(ordinary)-critical.*se(ordinary);
upper(ordinary)=slope(ordinary)+critical.*se(ordinary);
exact=testable & se==0;
p(exact & slope==0)=1; p(exact & slope~=0)=0;
lower(exact)=slope(exact); upper(exact)=slope(exact);
variable=testable & syy>0;
r2(variable)=max(0,min(1,1-sse(variable)./syy(variable)));
first=nan(size(n)); last=first;
for j=1:numel(years)
    first(valid(:,j) & isnan(first))=years(j);
    last(valid(:,j))=years(j);
end
result=struct('slope',slope,'p',p,'significant',p<0.05, ...
    'n_years',n,'testable',testable,'slope_se',se, ...
    'ci_lower',lower,'ci_upper',upper,'r_squared',r2, ...
    'first_year',first,'last_year',last);
end
