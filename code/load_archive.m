function load_archive(root,folder)
%load_archive - Recover grid statistics from the archived MAT files
%  load_archive(root,folder) bypasses the monthly NetCDF step.
%  root is the analysis archive containing inputs and plotting.

if ~isfolder(folder), mkdir(folder); end
base=fullfile(root,'inputs');
g=load(fullfile(base,'gridpoint_MHW_metrics_1993_2025.mat'));
o=load(fullfile(base,'mhw_surface_bottom_overlap_data.mat'),'grid_index','day_counts');
b=load(fullfile(base,'bottom_event_surface_overlap_data.mat'),'grid_index','no_overlap_total_mhw_days');
assert(isequal(g.grid_index,o.grid_index))
[ok,ix]=ismember(g.grid_index,int64(b.grid_index));
assert(all(ok))

%% Require complete temperature at both depths
bad=[];
for k=0:7
    file=fullfile(base,'coverage',sprintf('coverage_group_%d.json',k));
    a=jsondecode(fileread(file));
    for i=1:numel(a.missing)
        bad(end+1)=a.missing{i}{2};
    end
end
keep=~ismember(g.grid_index,bad);
G.grid=double(g.grid_index(keep));
G.eco=double(g.ecoregion_code(keep));
G.mld=g.mean_mld_to_bottom_depth(keep);
G.surface=g.surface_mean_metrics(keep,:);
G.bottom=g.bottom_mean_metrics(keep,:);
G.st=g.surface_trends_per_decade(keep,:);
G.bt=g.bottom_trends_per_decade(keep,:);
G.sp=g.surface_trend_p(keep,:);
G.bp=g.bottom_trend_p(keep,:);
G.sn=g.surface_trend_n_years(keep,:);
G.bn=g.bottom_trend_n_years(keep,:);
G.days=double(o.day_counts(keep,:));
G.days(:,4)=double(b.no_overlap_total_mhw_days(ix(keep)));
G.days(:,5)=G.days(:,2)-G.days(:,4);
assert(all(G.days(:,5)>=0))
save(fullfile(folder,'cells.mat'),'-struct','G','-v7')

%% Region and realm lookup, including regions without shallow cells
a=load(fullfile(root,'plotting','FigS2','data','ecoregion_area_mean_plot_data.mat'));
[ok,ix]=ismember(double(a.ecoregion_code(:)),double(g.ecoregion_codes(:)));
assert(all(ok))
D.code=double(a.ecoregion_code(:));
D.realm=double(g.ecoregion_realm_codes(ix)); D.realm=D.realm(:);
D.pct=a.shallow_area_percent(:);
D.ab=[g.realm_abbreviations(:)' {'Globe'}];
D.lon=g.grid_longitude_axis(:);
D.lat=g.grid_latitude_axis(:);
% Use the stored native coordinates, as in the original cosd weights.
[~,iy]=ind2sub([numel(D.lon) numel(D.lat)],double(g.grid_index(:)));
D.lat(iy)=double(g.grid_latitude(:));
save(fullfile(folder,'domain.mat'),'-struct','D','-v7')
area_mean(folder)
end
