function match_glodap(root,folder)
%match_glodap - Read GLORYS at the selected cells and dates
%  match_glodap(root,folder) after prepare_glodap

D=load(fullfile(folder,'domain.mat'));
P=load(fullfile(folder,'observations.mat'));
fields={'surfaceT','bottomT'};
P.model_theta=nan(size(P.date));
ym=floor(P.date/100);
for layer=0:1
    for t=unique(ym(P.layer==layer))'
        j=find(P.layer==layer & ym==t);
        [id,~,row]=unique(P.grid_index(j));
        v=read_month(root,fields{layer+1},floor(t/100),mod(t,100),id,D.lon,D.lat);
        P.model_theta(j)=double(v(sub2ind(size(v),row,mod(P.date(j),100))));
    end
end
ok=isfinite(P.model_theta);
names=fieldnames(P);
for k=1:numel(names)
    P.(names{k})=P.(names{k})(ok);
end
save(fullfile(folder,'pairs.mat'),'-struct','P','-v7')
end
