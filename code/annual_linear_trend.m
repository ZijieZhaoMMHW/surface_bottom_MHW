function result=annual_linear_trend(values,years)
%annual_linear_trend - Fit one linear trend per grid cell using regress
%  result=annual_linear_trend(values,1993:2025)
%  Rows are grid cells and columns are calendar years. Slopes are per year.

years=double(years(:));
values=double(values);
assert(size(values,2)==numel(years) && all(isfinite(years)) && all(diff(years)>0))
assert(~any(isinf(values(:))))

n=sum(isfinite(values),2);
slope=nan(size(n));
p=slope; se=slope; r2=slope;
first=slope; last=slope;
ci=nan(size(values,1),2);

for i=1:size(values,1)
    if n(i)==0, continue; end
    ind=isfinite(values(i,:));
    x=years(ind);
    y=values(i,ind)';
    first(i)=x(1);
    last(i)=x(end);
    if n(i)<3, continue; end

    % A constant series has no trend and undefined R squared.
    if all(y==y(1))
        slope(i)=0;
        p(i)=1;
        se(i)=0;
        ci(i,:)=0;
        continue
    end

    % Centre the years without closing gaps in the time series.
    x=x-mean(x);
    [b,bint,~,~,stats]=regress(y,[ones(size(x)) x]);
    slope(i)=b(2);
    ci(i,:)=bint(2,:);
    r2(i)=stats(1);
    p(i)=stats(3);
    se(i)=sqrt(stats(4)/sum(x.^2));
end

result=struct('slope',slope,'p',p,'significant',p<0.05, ...
    'n_years',n,'testable',n>=3,'slope_se',se, ...
    'ci_lower',ci(:,1),'ci_upper',ci(:,2),'r_squared',r2, ...
    'first_year',first,'last_year',last);
end
