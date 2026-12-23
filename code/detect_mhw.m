function [surface_ts,bottom_ts,keep]=detect_mhw(surface,bottom,time)
%detect_mhw - Detect MHWs at the two depths separately
%  [surface_ts,bottom_ts,keep]=detect_mhw(surface,bottom,time)
%  Input matrices are point x day. Only complete pairs enter the analysis.

assert(isequal(size(surface),size(bottom)) && numel(time)==size(surface,2))
assert(isequal(time(:)',datenum(1993,1,1):datenum(2025,12,31)))
keep=all(isfinite(surface) & isfinite(bottom),2);
surface_ts=one_layer(surface(keep,:),time);
bottom_ts=one_layer(bottom(keep,:),time);
end

function ts=one_layer(temp,time)
n=size(temp,1);
ts=nan(size(temp));
for i=1:128:n
    k=i:min(i+127,n);
    data=reshape(double(temp(k,:)),numel(k),1,[]);
    [~,~,~,v]=detects(data,time,datenum(1993,1,1),datenum(2022,12,31),time(1),time(end));
    ts(k,:)=reshape(v,numel(k),[]);
end
end
