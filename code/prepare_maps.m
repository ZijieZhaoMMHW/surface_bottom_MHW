function prepare_maps(folder,bathy)
%prepare_maps - MEOW polygons for Figs. 2-5 and the local grid for Fig. 1
%  prepare_maps(folder,bathy)

D=load(fullfile(folder,'domain.mat'));
S.ecoregion_code=D.code;
S.ecoregion_realm_code=D.realm;
S.shallow_grid_count=cellfun(@numel,D.grid);
S.realm_ecoregion_count=accumarray(D.realm,1);
S.realm_included_ecoregion_count=accumarray(D.realm,double(S.shallow_grid_count>0));
S.realm_abbreviation=D.ab(1:12);
S.realm_colors_rgb=[51 102 204;103 169 207;0 128 128;230 85 13;253 174 97;...
    215 48 39;230 171 2;188 128 189;49 163 84;166 206 57;166 118 29;106 61 154]/255;
S.support_class=1+(D.pct>0)+(D.pct>=.1)+(D.pct>=1)+(D.pct>=10)+(D.pct>=50);

%% Split the polygons at the Greenwich meridian for 0-360 plots
S.polygon_parts={};
S.part_region_index=[];
for i=1:numel(D.code)
    x=D.shape(i).X(:);
    y=D.shape(i).Y(:);
    k=find(diff([false;isfinite(x);false]));
    for j=1:2:numel(k)
        ix=k(j):k(j+1)-1;
        xy=[x(ix) y(ix)];
        for side=[-1 1]
            if ~any(side*xy(:,1)>0), continue; end
            part=split_ring(xy,side);
            if side<0, part(:,1)=part(:,1)+360; end
            if size(part,1)<3, continue; end
            S.polygon_parts{end+1}=part;
            S.part_region_index(end+1)=i;
        end
    end
end
save(fullfile(folder,'maps.mat'),'-struct','S','-v7')

%% Full depth and shallow cells in the North and East Barents Sea
G=load(fullfile(folder,'cells.mat'),'grid','surface','bottom');
p=D.shape(D.code==20018);
x=find(D.lon>=p.BoundingBox(1,1)-2 & D.lon<=p.BoundingBox(2,1)+2);
y=find(D.lat>=p.BoundingBox(1,2)-1 & D.lat<=p.BoundingBox(2,2)+1);
Z.longitude=D.lon(x);
Z.latitude=D.lat(y);
Z.boundary=[p.X(:) p.Y(:)];
[lon,lat]=meshgrid(Z.longitude,Z.latitude);
z=double(ncread(bathy,'deptho',[x(1) y(1)],[numel(x) numel(y)]))';
z(~inpolygon(lon,lat,p.X,p.Y) | z<=0)=NaN;
Z.bottom_depth_m=z;
Z.ocean_mask=isfinite(z);
Z.shallow_mask=z<400;
[i,j]=find(Z.shallow_mask);
Z.point_latitude_index=i;
Z.point_longitude_index=j;
grid=sub2ind([numel(D.lon) numel(D.lat)],x(j),y(i));
[Z.keep,id]=ismember(grid,G.grid);
Z.surface_metrics=nan(numel(grid),5);
Z.bottom_metrics=Z.surface_metrics;
Z.surface_metrics(Z.keep,:)=G.surface(id(Z.keep),:);
Z.bottom_metrics(Z.keep,:)=G.bottom(id(Z.keep),:);
Z.metadata.absolute_color_limits=[zeros(5,1) [3 3 75 95 50]'];
delta=[.95 1.5 60 80 15]';
Z.metadata.difference_color_limits=[-delta delta];
save(fullfile(folder,'barents.mat'),'-struct','Z','-v7')
end

function p=split_ring(xy,side)
keep=side*xy(:,1)>=0;
if all(keep), p=xy; return; end
p=[];
last=size(xy,1);
for i=1:size(xy,1)
    if keep(last)~=keep(i)
        a=xy(last,:); b=xy(i,:);
        p(end+1,:)=[0 a(2)-a(1)*(b(2)-a(2))/(b(1)-a(1))];
    end
    if keep(i), p(end+1,:)=xy(i,:); end
    last=i;
end
end
