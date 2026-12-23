function [mean_metric,annual_metric,trend_metric,p_metric,n_year]=mean_and_trend(mhw_ts,time)
%mean_and_trend - Mean and trend of surface or bottom MHW metrics
%  [m,a,t,p,n]=mean_and_trend(mhw_ts,time)
%
%  mhw_ts is point x day, with NaN outside MHWs. time is a vector of
%  consecutive serial dates covering complete calendar years.
%  Columns are frequency, maximum intensity, duration, cumulative
%  intensity and MHW days. Annual values are point x year x metric.
%  t is the slope per decade. p is the nominal two-sided p value.

time=time(:)';
yr=year(datetime(time,'ConvertFrom','datenum'));
years=yr(1):yr(end);
assert(all(diff(time)==1) && numel(time)==size(mhw_ts,2))
assert(time(1)==datenum(years(1),1,1) && time(end)==datenum(years(end),12,31))
n=size(mhw_ts,1);
ny=numel(years);
mean_metric=nan(n,5);
annual_metric=nan(n,ny,5);
annual_metric(:,:,1)=0;

%% Individual events
mask=isfinite(mhw_ts);
for k=1:ny
    annual_metric(:,k,5)=sum(mask(:,yr==years(k)),2);
end
for i=1:n
    cc=bwconncomp(mask(i,:),4);
    mean_metric(i,[1 5])=[cc.NumObjects nnz(mask(i,:))]/ny;
    if cc.NumObjects==0, continue; end
    event=zeros(cc.NumObjects,3);
    id=false(cc.NumObjects,ny);
    for j=1:cc.NumObjects
        ix=cc.PixelIdxList{j};
        intensity=mhw_ts(i,ix);
        event(j,:)=[max(intensity) numel(ix) sum(intensity)];
        id(j,yr(min(ix))-years(1)+1:yr(max(ix))-years(1)+1)=true;
    end
    mean_metric(i,2:4)=mean(event,1);
    % Count a cross-year event in each year it touches. Only MHW days
    % are partitioned at 1 January.
    annual_metric(i,:,1)=sum(id,1);
    for k=find(any(id,1))
        annual_metric(i,k,2:4)=mean(event(id(:,k),:),1);
    end
end

%% Linear trends
trend_metric=nan(n,5);
p_metric=nan(n,5);
n_year=zeros(n,5);
for k=1:5
    a=annual_linear_trend(annual_metric(:,:,k),years);
    trend_metric(:,k)=10*a.slope;
    p_metric(:,k)=a.p;
    n_year(:,k)=a.n_years;
end
end
