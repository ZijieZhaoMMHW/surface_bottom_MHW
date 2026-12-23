function fig=local_example(S,D)
% North and East Barents Sea, Fig. 1
idx=sub2ind(size(S.bottom_depth_m),double(S.point_latitude_index),double(S.point_longitude_index));
keep=S.keep;
assert(nnz(keep)==73518 && nnz(S.shallow_mask)==73522 && isequal(sort(idx(:)),find(S.shallow_mask)));
idx=idx(keep);
m={S.surface_metrics(keep,:),S.bottom_metrics(keep,:),S.bottom_metrics(keep,:)-S.surface_metrics(keep,:)};
w=cosd(double(S.latitude(double(S.point_latitude_index(keep)))));
for layer=1:2
 a=w(:)'*double(m{layer})/sum(w);
 b=reshape(D.A(D.codes==20018,1,layer,:),1,5);
 assert(max(abs(a-b))<1e-4);
end
titles={'Frequency','Max. intensity','Duration','Cumul. intensity','MHW days','Bottom depth'};
units={'events yr^{-1}','°C','days','°C days','days yr^{-1}','m'};
labels={'Surface','Bottom','Bottom − surface'};
seq={nclCM('MPL_viridis',15),nclCM('MPL_OrRd',15),nclCM('MPL_Blues',15),nclCM('MPL_Purples',19),nclCM('MPL_Greens',15)};
div=nclCM('cmocean_balance',17);
% Add room for vertical depth scales without shrinking the six map columns.
canvasW=34; scale=32/canvasW;
fig=erc_canvas(canvasW,24);
L=.071*scale;W=.146*scale;step=.154*scale;
H=W*canvasW/24*range(S.latitude)/range(S.longitude)/cosd(mean(S.latitude));
rows=[.923-H .923-2*H-.014 .087];
for c=1:6
 x=L+(c-1)*step;
 header_label(fig,x+W/2,.977,titles{c},35);
 header_label(fig,x+W/2,.948,['(' units{c} ')'],29);
 for r=1:3
  if c==6 && r==3,continue;end
  y=rows(r);
  if c<=5
   v=nan(size(S.bottom_depth_m),'single');v(idx)=single(m{r}(:,c));
   if r<=2
    cm=seq{c};lim=double(S.metadata.absolute_color_limits(c,:));
   else
    cm=div;lim=double(S.metadata.difference_color_limits(c,:));
   end
   id=5*(r-1)+c;
  elseif r==1
   v=log10(S.bottom_depth_m);cm=nclCM('cividis',18);lim=[0 4];id=16;
  else
   v=nan(size(S.bottom_depth_m));v(S.ocean_mask)=2;v(S.shallow_mask)=1;
   cm=[.20 .65 .43;.49 .59 .73];lim=[.5 2.5];id=17;
  end
  [ax,h]=map_panel(fig,[x y W H],S,v,lim,cm);
  assert(isequaln(h.CData,v));outer_ticks(ax,r==3 || (r==2 && c==6),c==1);
  panel_id(ax,id); set(findall(ax,'Tag','map_id'),'FontSize',36);
  if c==1
   text(ax,-.401,.5,labels{r},'Units','normalized','Rotation',90,'FontSize',35,...
     'FontWeight','bold','HorizontalAlignment','center','VerticalAlignment','middle');
  end
  if c<=5 && r>1
   offset=.022+.027*(r==3);
   color_key(fig,[x+.011*scale y-offset W-.022*scale .011],cm,lim,linspace(lim(1),lim(2),3),r-1);
  elseif c==6
   % Both depth panels share the column heading and the same row positions.
   cb=colorbar(ax,'eastoutside');
   cb.Units='normalized';
   cb.Position=[x+W+.008 y .009 H];
   set(cb,'FontName','Arial','FontSize',26,'LineWidth',2.2,'Color','k',...
       'TickDirection','out','TickLabelInterpreter','tex','Box','on');
   if r==1
    cb.Ticks=0:4; cb.TickLabels={'1','10','10^{2}','10^{3}','10^{4}'};
   else
    cb.Ticks=[1 2]; cb.TickLabels={'<400 m','≥400 m'};
   end
   ax.Position=[x y W H];
  end
 end
end
end
function [ax,h] = map_panel(fig,position,S,raster,limits,cmap)
ax = axes('Parent',fig,'Position',position,'FontSize',28,'Color',[.92 .94 .95]);
axes(ax);
m_proj('Equidistant Cylindrical','lon',[S.longitude(1) S.longitude(end)], ...
    'lat',[S.latitude(1) S.latitude(end)]);
[x,~] = m_ll2xy(S.longitude,zeros(numel(S.longitude),1),'clip','off');
[~,y] = m_ll2xy(zeros(numel(S.latitude),1),S.latitude,'clip','off');
h = imagesc(ax,[x(1) x(end)],[y(1) y(end)],raster);
set(h,'AlphaData',isfinite(raster),'AlphaDataMapping','none');
set(ax,'YDir','normal'); hold(ax,'on');
draw_meow_boundaries({S.boundary},2.2);
m_contour(S.longitude,S.latitude,S.bottom_depth_m,[400 400], ...
    'Color',[.85 .10 .60],'LineWidth',1.6);
% Land is last so neither raster nor boundary lines paint over it.
m_coast('patch',[.70 .70 .70],'edgecolor','k','linewidth',1.8);
m_grid('xtick',[20 40 60],'ytick',[65 75 85],'tickdir','out', ...
    'linestyle','none','box','on','backcolor',[.92 .94 .95], ...
    'fontsize',30,'fontname','Arial','linewidth',3);
ax.Tag='publication_map';
colormap(ax,cmap); caxis(ax,limits);
ax.Position = position;
end
