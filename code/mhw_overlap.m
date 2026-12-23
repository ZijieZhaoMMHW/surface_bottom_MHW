function [days,fraction,R,missed]=mhw_overlap(surface_ts,bottom_ts)
%mhw_overlap - Daily concurrence of surface and bottom MHWs
%  [days,fraction,R,missed]=mhw_overlap(surface_ts,bottom_ts)
%
%  Inputs are point x day arrays of anomalies from detects.m.
%  Columns 1-3 give surface only, bottom only and concurrent days.
%  Columns 4-5 split bottom only into days from events with no overlap
%  and non-concurrent days from events with partial overlap.
%  fraction is in percent. R and missed are dimensionless.

assert(isequal(size(surface_ts),size(bottom_ts)))
s=isfinite(surface_ts);
b=isfinite(bottom_ts);
days=[sum(s & ~b,2) sum(b & ~s,2) sum(s & b,2)];
days(:,4)=0;
for i=1:size(b,1)
    cc=bwconncomp(b(i,:),4);
    for j=1:cc.NumObjects
        k=cc.PixelIdxList{j};
        if ~any(s(i,k))
            days(i,4)=days(i,4)+numel(k);
        end
    end
end
days(:,5)=days(:,2)-days(:,4);
fraction=100*days./sum(days(:,1:3),2);
R=days(:,2)./sum(s,2);
R(~any(s,2))=NaN;
missed=days(:,2)./sum(b,2);
end
