function v=read_month(root,field,y,m,grid,lon,lat)
%read_month - Daily GLORYS values at selected cell centres
%  v=read_month(root,'bottomT',1993,1,grid,lon,lat)
%  grid contains linear indices on the longitude x latitude grid.

grid=double(grid(:));
lon=double(lon(:));
lat=double(lat(:));
var=field;
if strcmp(field,'surfaceT'), var='thetao'; end
file=fullfile(root,['GLORYS_' field],num2str(y),...
    sprintf('GLORYS12_%s_daily_%04d%02d.nc',field,y,m));
dates=datenum(y,m,1):datenum(y,m+1,1)-1;
t=netcdf_daily_time(file);
assert(numel(t)==numel(dates) && all(abs(t-dates)<1e-6),'Check dates in %s',file)
info=ncinfo(file,var);
dims={info.Dimensions.Name};
assert(isequal(dims,{'longitude','latitude','time'}) || ...
    (strcmp(var,'thetao') && isequal(dims,{'longitude','latitude','depth','time'})))
assert(isequal(info.Size(1:2),[numel(lon) numel(lat)]))
if strcmp(var,'thetao')
    dep=ncread(file,'depth');
    assert(abs(double(dep(1))-.494025)<1e-4)
end
if m==1
    assert(max(abs(double(ncread(file,'longitude'))-lon))<1e-4)
    assert(max(abs(double(ncread(file,'latitude'))-lat))<1e-4)
end

%% Read one rectangle for each occupied tile
[x,y]=ind2sub([numel(lon) numel(lat)],grid(:));
tile=floor((x-1)/256)+ceil(numel(lon)/256)*floor((y-1)/256);
v=nan(numel(grid),numel(t),'single');
for id=unique(tile)'
    i=find(tile==id);
    x0=min(x(i)); y0=min(y(i));
    nx=max(x(i))-x0+1; ny=max(y(i))-y0+1;
    k=sub2ind([nx ny],x(i)-x0+1,y(i)-y0+1);
    if numel(dims)==4
        a=ncread(file,var,[x0 y0 1 1],[nx ny 1 numel(t)]);
    else
        a=ncread(file,var,[x0 y0 1],[nx ny numel(t)]);
    end
    a=reshape(a,[],numel(t));
    v(i,:)=a(k,:);
end
end
