function time = netcdf_daily_time(filename)
units = ncreadatt(filename,'time','units');
parts = regexp(units, ...
    '^(seconds|hours|days|minutes) since (\d{4}-\d{2}-\d{2})(?:[ T](\d{2}:\d{2}:\d{2}))?', ...
    'tokens','once');
assert(~isempty(parts),'Unsupported NetCDF time units: %s',units);
epoch = datenum(parts{2},'yyyy-mm-dd');
if numel(parts)>=3 && ~isempty(parts{3})
    clock = sscanf(parts{3},'%d:%d:%d');
    epoch = epoch + (clock(1)*3600+clock(2)*60+clock(3))/86400;
end
switch parts{1}
    case 'seconds', factor = 1/86400;
    case 'minutes', factor = 1/1440;
    case 'hours', factor = 1/24;
    case 'days', factor = 1;
end
time = reshape(epoch+double(ncread(filename,'time'))*factor,1,[]);
end
