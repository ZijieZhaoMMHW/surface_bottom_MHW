function f=global_panels(S,D,name)
% Use MEOW polygons as geographic labels for shallow-cell summaries.
[ok,idx]=ismember(double(S.ecoregion_code(:)),double(D.codes(:)));
assert(nnz(ok)==229 && numel(unique(idx(ok)))==229);
S.code=idx; S.code(~ok)=230;
S.labels=D.ab;
S.div=nclCM('cmocean_balance',17);
S.rgb=[.92 .60 .16;.14 .44 .70;.36 .36 .36];
if strcmp(name,'Fig5'), f=daily_figure(D,S);return;end
trend=strcmp(name,'Fig3');corr=strcmp(name,'Fig4');sig=strcmp(name,'FigS4');
titles={'Frequency','Max. intensity','Duration','Cumul. intensity','MHW days'};
units={'events yr^{-1}','°C','days','°C days','days yr^{-1}'};
label={'Surface','Bottom','Bottom − surface'};
seq={'MPL_viridis','MPL_OrRd','MPL_Blues','MPL_Purples','MPL_Greens'};
hi=[3 3 75 95 50];delta=[.95 1.5 60 80 15];
if trend,hi=[2 .5 60 100 50];delta=hi;end
if corr,label={'|Mean contrast|','|Trend contrast|'};end
W=.175; X=.064+(0:4)*.188;
if sig
 f=erc_canvas(36,9.45); Y=[.553 .191]; H=.316;
elseif corr
 f=erc_canvas(36,14); Y=[.684 .447]; H=.213;
else
 f=erc_canvas(36,19.6);Y=[.771 .604 .359]; H=.152;
end
for col=1:5
 x=X(col);
 if corr || sig
  header_label(f,x+W/2,Y(1)+H+.047,titles{col},33);
 else
  header_label(f,x+W/2,.977,titles{col},33);
  u=units{col};if trend,u=[u ' decade^{-1}'];end
  header_label(f,x+W/2,.942,['(' u ')'],26);
 end
 for r=1:numel(Y)
  if sig
   v=D.P(:,r,col);cm=nclCM('MPL_viridis',15);lim=[0 100];
  elseif corr
   v=D.R(:,r,col,1);v(~(D.R(:,r,col,2)<.05))=NaN;cm=S.div;lim=[-1 1];
  else
   M=squeeze(D.A(:,1+trend,:,col));M(:,3)=M(:,2)-M(:,1);
   v=M(:,r);
   if r<3 && ~trend,cm=nclCM(seq{col},15);lim=[0 hi(col)];
   else,cm=S.div;lim=[-1 1]*delta(col);end
  end
  ax=world_map(f,[x Y(r) W H],S,v,cm,lim,(r-1)*5+col,r==numel(Y),col==1);
  if col==1
    lbl=label{r}; if r==3,lbl='B − S';end; text(ax,-.27,.5,lbl,'Units','normalized','Rotation',90,'HorizontalAlignment','center',...
      'VerticalAlignment','middle','FontWeight','bold','FontSize',28,'Interpreter','none');
  end
  if ~sig && ~corr && r>=2
   cy=Y(r)-.022-.026*(r==3);
   color_key(f,[x+.014 cy W-.028 .011],cm,lim,linspace(lim(1),lim(2),5),1+(r==3 || trend));
  end
 end
 if sig, continue;end
 if corr
   data=squeeze(D.K(:,:,col,1));pos=[x .107 W .172];id=10+col;
 else
   data=squeeze(D.L(:,1+trend,:,col));data(:,3)=data(:,2)-data(:,1);
   pos=[x+.007 .085 W-.014 .142];id=15+col;
 end
 ax=axes(f,'Position',pos);
 b=bar(ax,1:13,data,.99,'grouped','EdgeColor','none');hold(ax,'on');
 for q=1:numel(b),b(q).FaceColor=S.rgb(q,:);end
 set(ax,'XLim',[.45 13.55],'XTick',1:13,'XTickLabel',S.labels,'FontSize',23,...
     'Box','on','LineWidth',2.5,'YGrid','on','TickLength',[.007 .007]);
 xtickangle(ax,68);
 if corr
  ylim(ax,[-.78 .16]);yticks(ax,[-.6 -.4 -.2 0]);if col>1,ax.YTickLabel={};end
  for q=1:2
   xx=b(q).XEndPoints;valid=D.K(:,q,col,2)<.05;
   text(ax,xx(valid),data(valid,q)-.05,'*','HorizontalAlignment','center','FontSize',24,'FontWeight','bold');
  end
 else
   low=min(0,min(data(:)));high=max(data(:));span=high-low;
   ylim(ax,[low-.07*span high+.23*span]);
 end
 xline(ax,12.5,':','Color',[.22 .22 .22],'LineWidth',1.6);
 text(ax,.02,.994,char(96+id),'Units','normalized','VerticalAlignment','top','FontWeight','bold','FontSize',29);
end
if corr
 color_key(f,[.313 .378 .408 .015],S.div,[-1 1],-1:.5:1,0);
 header_label(f,.241,.386,'Pearson r',28);
 legend_line(f,[.339 .555],.309,S.rgb,label,27);
elseif sig
 color_key(f,[.372 .089 .44 .022],cm,[0 100],0:20:100,0);
 header_label(f,.212,.099,'Area with significant trends (%)',27);
else
 legend_line(f,[.30 .448 .584],.26,S.rgb,label,27);
end
end

function legend_line(f,starts,y,colors,names,sz)
for k=1:numel(names)
 x=starts(k);h=.37/f.Position(4);
 annotation(f,'rectangle',[x y-h/2 .020 h],'FaceColor',colors(k,:),'EdgeColor','none');
 annotation(f,'textbox',[x+.024 y-h min(.30,.975-x) h*2],'String',names{k},'FontName','Arial','FontSize',sz,'Margin',0,...
    'EdgeColor','none','VerticalAlignment','middle','Interpreter','none');
end
end
function ax=world_map(f,pos,S,v,cm,lim,id,showX,showY)
assert(numel(v)==229);
v=[v(:);NaN];
ax=axes('Parent',f,'Position',pos,'SortMethod','childorder');axes(ax);
m_proj('Equidistant Cylindrical','lon',[0 360],'lat',[-80 90]);hold(ax,'on');
for part=1:numel(S.polygon_parts)
 xy=S.polygon_parts{part};
 [x,y]=m_ll2xy(xy(:,1),xy(:,2),'clip','off');
 value=v(S.code(S.part_region_index(part)));
 if isfinite(value)
   k=max(1,min(size(cm,1),1+floor(size(cm,1)*(value-lim(1))/diff(lim))));rgb=cm(k,:);
 else
   rgb=[.85 .85 .85];
 end
 patch(ax,x,y,rgb,'EdgeColor','k','LineWidth',.83,'UserData',value);
end
m_coast('patch',[.70 .70 .70],'edgecolor','k','linewidth',1.22);
m_grid('xtick',[60 180 300],'xticklabels',char('60^{\circ}','180^{\circ}','300^{\circ}'),...
    'ytick',[-60 0 60],'tickdir','out','linestyle','none','box','on','backcolor',[.93 .95 .97],...
    'fontsize',24,'fontname','Arial','linewidth',1.3);
delete(findall(ax,'Tag','m_grid_xticks-upper'));
uistack(findall(ax,'Tag','m_coast'),'top');uistack(findall(ax,'Type','line'),'top');
outer_ticks(ax,showX,showY);ax.Position=pos;panel_id(ax,id);
end
function f=daily_figure(D,S)
f=erc_canvas(36,15.5);
heads={'Surface only','Bottom only','Both layers','Bottom only / surface','R vs. relative MLD'};
cm={nclCM('MPL_YlGnBu',15),nclCM('MPL_OrRd',15),S.div};
lims=[0 100;0 1.25;-1 1];
for c=1:5
 x=.064+.188*(c-1);
 if c<=3
  v=D.D(:,c);j=1;
 elseif c==4
  v=D.D(:,6);j=2;
 else
  v=D.H(:,1);v(~(D.H(:,2)<.05))=NaN;j=3;
 end
 world_map(f,[x .742 .175 .192],S,v,cm{j},lims(j,:),c,true,c==1);
 header_label(f,x+.0875,.969,heads{c},32);
end
color_key(f,[.092 .681 .492 .015],cm{1},[0 100],0:20:100,0);
color_key(f,[.64 .681 .15 .015],cm{2},[0 1.25],[0 .5 1 1.25],1);
color_key(f,[.828 .681 .15 .015],cm{3},[-1 1],-1:.5:1,0);
header_label(f,.338,.623,'Share of MHW days (%)',26);
header_label(f,.715,.623,'Days per surface MHW day',25);
header_label(f,.903,.623,'Pearson r',26);
colors=[23 59 112;39 157 176;148 210 186;240 180 92]/255;
legend_line(f,[.115 .393 .663 .806],.563,colors,{'Bottom only, no event overlap','Bottom only, partial overlap','Both layers','Surface only'},27);
ax=axes(f,'Position',[.075 .333 .912 .194]);
b=bar(ax,1:13,D.J(:,[4 5 3 1]),.77,'stacked','EdgeColor','none');
for j=1:4,b(j).FaceColor=colors(j,:);end
set(ax,'XLim',[.4 13.6],'YLim',[0 100],'XTick',[],'YTick',0:25:100,'Box','on','FontSize',26,'LineWidth',2.6);
ylabel(ax,'MHW days (%)','FontSize',27);hold(ax,'on');xline(ax,12.5,':','LineWidth',2);
text(ax,-.073,.98,'f','Units','normalized','FontSize',32,'FontWeight','bold');
ax=axes(f,'Position',[.075 .088 .912 .194]);
bar(ax,1:13,D.rh,.77,'FaceColor',[.14 .44 .70],'EdgeColor','none');
set(ax,'XLim',[.4 13.6],'YLim',[-1 0],'YTick',-1:.25:0,'XTick',1:13,'XTickLabel',S.labels,'Box','on','FontSize',26,'LineWidth',2.6);
xtickangle(ax,0);ylabel(ax,'Mean r','FontSize',27);hold(ax,'on');xline(ax,12.5,':','LineWidth',2);
text(ax,-.073,.98,'g','Units','normalized','FontSize',32,'FontWeight','bold');
end
