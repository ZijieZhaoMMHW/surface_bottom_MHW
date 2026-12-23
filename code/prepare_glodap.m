function P=prepare_glodap(file,bathy,folder)
%prepare_glodap - Select GLODAPv3 samples for comparison with GLORYS
%  P=prepare_glodap(file,bathy,folder)
%  Use the native shallow domain before the complete-record mask.

D=load(fullfile(folder,'domain.mat'));
fields={'year','month','day','depth','temperaturef','salinityf','theta',...
    'longitude','latitude','cruise','station','cast','bottomdepth'};
a=load(file,fields{:});
for k=1:numel(fields)
    v=a.(fields{k});
    a.(fields{k})=double(v(:));
end
ok=a.year>=1993 & a.year<=2025 & a.depth>=0 & a.depth<=450 & ...
    a.temperaturef==2 & a.salinityf==2 & a.theta>-10 & a.theta<50 & ...
    isfinite(a.cruise+a.station+a.longitude+a.latitude+a.month+a.day) & ...
    abs(a.latitude)<=90 & a.month>=1 & a.month<=12 & a.day>=1 & a.day<=31;
for k=1:numel(fields)
    a.(fields{k})=a.(fields{k})(ok);
end
a.cast(~isfinite(a.cast) | a.cast<0)=-1;
date=a.year*10000+a.month*100+a.day;
[y,m,d]=datevec(datenum(a.year,a.month,a.day));
valid=date==y*10000+m*100+d;

%% Nearest grid centre, including longitudes at the dateline
lon=mod(a.longitude-D.lon(1),360)+D.lon(1);
x=nearest_cell(D.lon,lon);
x(lon>(D.lon(end)+D.lon(1)+360)/2)=1;
y=nearest_cell(D.lat,a.latitude);
depth=double(ncread(bathy,'deptho'));
grid=sub2ind(size(depth),x,y);
bd=depth(grid);
codes=repelem(D.code,cellfun(@numel,D.grid));
[in,ix]=ismember(grid,vertcat(D.grid{:}));
h=sind((D.lat(y)-a.latitude)/2).^2+cosd(a.latitude).*cosd(D.lat(y)).*sind((D.lon(x)-lon)/2).^2;
distance=2*6371.0088*asin(sqrt(min(1,max(0,h))));
valid=valid & in & distance<=8;
sd=a.bottomdepth;
tol=max(10,.1*bd);
surface=valid & a.depth<=5;
bottom=valid & isfinite(sd) & sd>0 & abs(sd-bd)<=tol & a.depth<=sd+2 & ...
    sd-a.depth<=max(10,.1*sd) & abs(a.depth-bd)<=tol;

%% One depth per cruise, station, cast, date, grid cell and layer
key=[a.cruise a.station a.cast date grid];
pairs=cell(2,1);
for layer=0:1
    if layer==0
        j=find(surface);
        delta=a.depth(j);
    else
        j=find(bottom);
        delta=abs(a.depth(j)-bd(j));
    end
    [~,~,group]=unique(key(j,:),'rows');
    near=accumarray(group,delta,[],@min);
    keep=abs(delta-near(group))<=1e-6;
    group=group(keep);
    j=j(keep);
    i=accumarray(group,j,[],@min);
    p.layer=repmat(layer,size(i));
    p.cruise=a.cruise(i);
    p.station=a.station(i);
    p.cast=a.cast(i);
    p.date=date(i);
    p.grid_index=grid(i);
    p.ecoregion_code=codes(ix(i));
    p.observed_theta=accumarray(group,a.theta(j),[],@mean);
    p.observed_depth_m=accumarray(group,a.depth(j),[],@mean);
    p.model_bottom_depth_m=bd(i);
    p.station_bottom_depth_m=sd(i);
    p.horizontal_distance_km=distance(i);
    pairs{layer+1}=p;
end
P=join_cells(pairs);
save(fullfile(folder,'observations.mat'),'-struct','P','-v7')
end

function i=nearest_cell(axis,x)
mid=(axis(1:end-1)+axis(2:end))/2;
i=discretize(x,[-Inf;mid;Inf],'IncludedEdge','right');
end
