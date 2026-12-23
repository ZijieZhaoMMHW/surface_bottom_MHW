function data=area_mean(folder)
%area_mean - Compare surface and bottom MHWs across ecoregions and realms
%  data=area_mean(folder)
%  A and L are region x mean/trend x surface/bottom x metric.
%  R and K are region x mean/trend x metric x coefficient/p value.
%  The last row of the realm arrays is the global estimate.

G=load(fullfile(folder,'cells.mat'));
M=load(fullfile(folder,'domain.mat'));
[~,iy]=ind2sub([numel(M.lon) numel(M.lat)],G.grid);
w=cosd(M.lat(iy));
[ok,id]=ismember(G.eco,M.code);
assert(all(ok) && all(isfinite(G.mld)))
realm=M.realm(id);
codes=unique(G.eco);
[~,loc]=ismember(codes,M.code);
nr=numel(codes);

%% Pair the layers separately for each metric
s=[G.surface G.st];
b=[G.bottom G.bt];
missing=~isfinite(s+b);
s(missing)=NaN;
b(missing)=NaN;
p=[G.sp G.bp];
sig=100*double(p<.05);
sig(~isfinite(p))=NaN;
d=double(G.days);
den=sum(d(:,1:3),2);
frac=100*d./den;
ratio=d(:,2)./(d(:,1)+d(:,3));
ratio(d(:,1)+d(:,3)==0)=NaN;
missed=d(:,2)./(d(:,2)+d(:,3));
daily=[frac ratio 100*missed];

%% Ecoregions, 12 realms and Globe
for i=1:nr+13
    if i<=nr
        j=find(G.eco==codes(i));
    elseif i<=nr+12
        j=find(realm==i-nr);
    else
        j=(1:numel(w))';
    end
    v=w(j);
    x=G.mld(j);
    a=weighted(s(j,:),v);
    h=weighted(b(j,:),v);
    A(i,:,:,:)=permute(reshape([a;h],[2 5 2]),[3 1 2]);
    [r,pr]=correlation(x,abs(b(j,:)-s(j,:)));
    R(i,:,:,:)=permute(reshape([r pr],[5 2 2]),[2 1 3]);
    D(i,:)=weighted(daily(j,:),v);
    if i<=nr
        P(i,:,:)=reshape(weighted(sig(j,:),v),5,2)';
        [H(i,1),H(i,2)]=correlation(x,ratio(j));
        area(i,1)=sum(v(isfinite(x+ratio(j))));
    end
end

%% Fig. 5g averages within-ecoregion correlations
for i=1:13
    j=M.realm(loc)==i | i==13;
    rh(i,1)=weighted(H(j,1),area(j));
end
data.codes=codes;
data.ab=M.ab;
data.A=A(1:nr,:,:,:);
data.L=A(nr+1:end,:,:,:);
data.R=R(1:nr,:,:,:);
data.K=R(nr+1:end,:,:,:);
data.P=P;
data.D=D(1:nr,1:6);
data.J=D(nr+1:end,1:6);
data.H=H;
data.rh=rh;
data.missed=D(:,7);
data.area_R_gt_one=100*sum(w(ratio>1))/sum(w(isfinite(ratio)));
data.n_missed=nnz(isfinite(missed));
data.n_complete=numel(w);
data.n_mld_gt_one=nnz(G.mld>1);
data.r_capped=correlation(min(G.mld,1),abs(b-s));

%% Tables S2 and S3
for i=1:3
    j=true(size(w));
    if i==2, j=M.pct(id)>=1; end
    if i==3, j=M.pct(id)<1; end
    data.S2(i,:)=[numel(unique(G.eco(j))) nnz(j) 100*sum(w(j))/sum(w) ...
        weighted([s(j,1:5) b(j,1:5) daily(j,:)],w(j))];
end
years=min(G.sn(:,3),G.bn(:,3));
for i=1:3
    limit=[3 10 15];
    j=years>=limit(i);
    data.S3(i,:)=[nnz(j) 100*sum(w(j))/sum(w(years>=3)) ...
        weighted([s(j,6:10) b(j,6:10)],w(j))];
end
save(fullfile(folder,'summary.mat'),'-struct','data','-v7')
disp('Global means followed by trends, surface and bottom')
disp([squeeze(data.L(end,1,:,:));squeeze(data.L(end,2,:,:))])
fprintf('Bottom only %.4f%% of union days and %.4f%% of bottom days\n',data.J(end,2),data.missed(end))
end

function a=weighted(x,w)
ok=isfinite(x);
x(~ok)=0;
a=sum(x.*w,1)./sum(ok.*w,1);
end

function [r,p]=correlation(x,y)
% Unweighted spatial Pearson correlation with a separate mask per column
r=nan(1,size(y,2));
p=r;
for k=1:numel(r)
    j=isfinite(x) & isfinite(y(:,k));
    if nnz(j)<3 || range(x(j))==0 || range(y(j,k))==0, continue; end
    [r(k),p(k)]=corr(x(j),y(j,k));
end
end
