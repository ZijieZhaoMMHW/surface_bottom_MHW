function color_key(f,pos,cm,lim,ticks,ext,labels)
% Discrete horizontal colour scale with triangles at saturated limits.
ax=axes('Parent',f,'Position',pos,'Box','off','Color','none','YColor','none',...
    'YTick',[],'TickLength',[.012 .012],'LineWidth',2.2,'FontSize',26);
hold(ax,'on');
n=size(cm,1); edge=linspace(lim(1),lim(2),n+1);
for i=1:n
    patch(ax,edge([i i+1 i+1 i]),[0 0 1 1],cm(i,:),'EdgeColor','none');
end
dx=.042*diff(lim);
lo=lim(1); hi=lim(2);
if ext==2
    patch(ax,[lo lo-dx lo],[0 .5 1],cm(1,:),'EdgeColor','none','Clipping','off');
end
if ext>0
    patch(ax,[hi hi+dx hi],[0 .5 1],cm(end,:),'EdgeColor','none','Clipping','off');
end
outline=[lo hi hi+dx*(ext>0) hi lo lo-dx*(ext==2) lo];
plot(ax,outline,[0 0 .5 1 1 .5 0],'k','LineWidth',2.2,'Clipping','off');
set(ax,'XLim',lim,'YLim',[0 1],'XTick',ticks,'Layer','top');
if nargin<7, labels=arrayfun(@(v)sprintf('%g',v),ticks,'UniformOutput',false); end
ax.XTickLabel=labels;
end
