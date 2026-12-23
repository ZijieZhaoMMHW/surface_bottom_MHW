function check_daily(folder)
%check_daily - Compare daily and annual results for ecoregion 20169
%  check_daily(folder) uses the three archived files for ecoregion 20169.

a=load(fullfile(folder,'ecoregion_20169_temperature.mat'));
b=load(fullfile(folder,'ecoregion_20169.mat'));
c=load(fullfile(folder,'ecoregion_20169_summary.mat'));
time=datenum(1993,1,1):datenum(2025,12,31);
[s,d,keep]=detect_mhw(a.surface_temperature,a.bottom_temperature,time);
assert(all(keep))
fields={'frequency','max_intensity','duration','cumulative_intensity','number_of_mhw_days'};
for layer={'surface','bottom'}
    prefix=[layer{1} '_'];
    if strcmp(layer{1},'surface'), x=s; else, x=d; end
    y=b.([prefix 'mhw_ts']);
    assert(isequal(isfinite(x),isfinite(y)))
    assert(max(abs(x(isfinite(x))-y(isfinite(y))))<1e-9)
    [~,annual,trend,p]=mean_and_trend(x,time);
    for j=1:5
        test(annual(:,:,j),c.([prefix 'annual_' fields{j}]))
        test(trend(:,j),10*c.([prefix 'trend_' fields{j}]))
        test(p(:,j),c.([prefix 'trend_' fields{j} '_p']))
    end
end
disp('Daily and annual checks passed')
end

function test(a,b)
assert(isequal(isfinite(a),isfinite(b)))
assert(all(abs(a(isfinite(a))-b(isfinite(b)))<1e-9))
end
