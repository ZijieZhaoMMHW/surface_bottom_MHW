function run_region(code,root,bathy,folder)
%run_region - Process one ecoregion on the native GLORYS grid
%  run_region(20018,root,bathy,folder)

D=load(fullfile(folder,'domain.mat'));
grid=D.grid{D.code==code};
assert(~isempty(grid))
depth=double(ncread(bathy,'deptho'));
time=datenum(1993,1,1):datenum(2025,12,31);
[x,y]=ind2sub(size(depth),grid);
[~,order]=sortrows([floor((y-1)/256) floor((x-1)/256) grid]);
grid=grid(order);
chunks=cell(ceil(numel(grid)/8192),1);
for j=1:numel(chunks)
    k=(j-1)*8192+1:min(j*8192,numel(grid));
    id=grid(k);
    %% Monthly fields
    surface=nan(numel(k),numel(time),'single');
    bottom=surface;
    mld=zeros(numel(k),1);
    for year=1993:2025
        for month=1:12
            ix=(datenum(year,month,1):datenum(year,month+1,1)-1)-time(1)+1;
            surface(:,ix)=read_month(root,'surfaceT',year,month,id,D.lon,D.lat);
            bottom(:,ix)=read_month(root,'bottomT',year,month,id,D.lon,D.lat);
            h=read_month(root,'mlotst',year,month,id,D.lon,D.lat);
            mld=mld+sum(double(h),2);
        end
    end
    %% Surface and bottom MHWs
    [s,b,keep]=detect_mhw(surface,bottom,time);
    clear surface bottom
    a.grid=id(keep);
    a.mld=mld(keep)./numel(time)./depth(a.grid);
    assert(all(isfinite(a.mld)))
    [a.surface,~,a.st,a.sp,a.sn]=mean_and_trend(s,time);
    [a.bottom,~,a.bt,a.bp,a.bn]=mean_and_trend(b,time);
    a.days=mhw_overlap(s,b);
    chunks{j}=a;
    clear s b
end
G=join_cells(chunks);
G.eco=repmat(code,size(G.grid));
file=fullfile(folder,sprintf('region_%d.mat',code));
save([file '.partial.mat'],'-struct','G','-v7')
movefile([file '.partial.mat'],file,'f')
end
