function prepare_domain(meow,bathy,folder)
%prepare_domain - Assign GLORYS cell centres to MEOW ecoregions
%  prepare_domain(meow,bathy,folder)
%  meow is meow_ecos.shp. bathy contains longitude, latitude and deptho.

if ~isfolder(folder), mkdir(folder); end
lon=double(ncread(bathy,'longitude'));
lat=double(ncread(bathy,'latitude'));
depth=double(ncread(bathy,'deptho'));
assert(isequal(size(depth),[numel(lon) numel(lat)]))
assert(all(diff(lon)>0) && all(diff(lat)>0) && min(lon)<0)
shape=shaperead(meow);
code=[shape.ECO_CODE]';
realm=[shape.RLM_CODE]';
assert(numel(unique(code))==numel(shape))
n=numel(code);
area=zeros(n,2);
grid=cell(n,1);
name={shape.ECOREGION}';
ab={'ARC','TNA','TNP','TAT','WIP','CIP','EIP','TEP','TSA','TSF','TAU','SO','Globe'};

%% Fraction of model ocean area shallower than 400 m
for i=1:n
    box=shape(i).BoundingBox;
    ix=find(lon>=box(1,1) & lon<=box(2,1));
    iy=find(lat>=box(1,2) & lat<=box(2,2));
    j=find(isfinite(depth(ix,iy)) & depth(ix,iy)>0);
    [x,y]=ind2sub([numel(ix) numel(iy)],j);
    in=inpolygon(lon(ix(x)),lat(iy(y)),shape(i).X,shape(i).Y);
    k=sub2ind(size(depth),ix(x(in)),iy(y(in)));
    w=cosd(lat(iy(y(in))));
    grid{i}=k(depth(k)<400);
    area(i,:)=[sum(w) sum(w(depth(k)<400))];
end
pct=100*area(:,2)./area(:,1);
cells=vertcat(grid{:});
assert(numel(unique(cells))==numel(cells),'Overlapping MEOW cells')
save(fullfile(folder,'domain.mat'),'lon','lat','grid','code','name','realm','ab','pct','shape','-v7')
writematrix(sort(code(~cellfun(@isempty,grid))),fullfile(folder,'regions.txt'))
fprintf('%d ecoregions, %d shallow cells\n',nnz(~cellfun(@isempty,grid)),numel(cells))
end
