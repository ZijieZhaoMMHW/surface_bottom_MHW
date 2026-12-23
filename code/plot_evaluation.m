function fig=plot_evaluation(S)
% Supplementary Fig. S3
assert(S.complete);
fig=figure('Color','w','Position',[40 40 1300 1100],'Visible','off', ...
    'DefaultAxesFontName','Arial','DefaultTextFontName','Arial', ...
    'DefaultAxesFontSize',22,'DefaultTextFontSize',22);
set(fig,'PaperUnits','inches','PaperPosition',[0 0 13 11],'PaperSize',[13 11]);
layers={'surface','bottom'}; labels={'Surface','Bottom'}; colors=[.88 .47 .13;.12 .43 .69];
allTemperature=[]; allError=[];
for col=1:2
    D=S.(layers{col}); valid=isfinite(D.observed_theta) & isfinite(D.model_theta);
    allTemperature=[allTemperature;D.observed_theta(valid);D.model_theta(valid)]; %#ok<AGROW>
    allError=[allError;D.model_theta(valid)-D.observed_theta(valid)]; %#ok<AGROW>
end
limits=[floor(min(allTemperature)-1) ceil(max(allTemperature)+1)];
errorEdges=floor(min(allError)*2)/2:.5:ceil(max(allError)*2)/2;
histogramTop=0;
for col=1:2
    D=S.(layers{col}); valid=isfinite(D.observed_theta) & isfinite(D.model_theta);
    fractions=histcounts(D.model_theta(valid)-D.observed_theta(valid),errorEdges,'Normalization','probability');
    histogramTop=max(histogramTop,max(fractions));
end
histogramTop=ceil(histogramTop/.05)*.05;
for col=1:2
    D=S.(layers{col}); stats=S.([layers{col} '_statistics']);
    valid=isfinite(D.observed_theta) & isfinite(D.model_theta);
    o=D.observed_theta(valid); m=D.model_theta(valid); e=m-o;
    ax=axes('Parent',fig,'Position',[.12+(col-1)*.43 .50 .36 .42], ...
        'FontSize',22,'LineWidth',2.4,'Box','on','Layer','top');
    scatter(ax,o,m,22,colors(col,:),'filled','MarkerFaceAlpha',.4); hold(ax,'on');
    plot(ax,limits,limits,'k-','LineWidth',2.4);
    xlim(ax,limits); ylim(ax,limits); axis(ax,'square');
    xlabel(ax,'GLODAP potential temperature (^{\circ}C)','FontSize',22);
    ylabel(ax,'GLORYS potential temperature (^{\circ}C)','FontSize',22);
    title(ax,labels{col},'FontSize',26);
    text(ax,.03,.96,char('a'+col-1),'Units','normalized','FontSize',26,'FontWeight','bold','VerticalAlignment','top');
    label=sprintf('n = %d\nBias = %.2f ^{\\circ}C\nRMSE = %.2f ^{\\circ}C\nr = %.2f',stats.n_pairs,stats.bias,stats.rmse,stats.r);
    text(ax,.98,.03,label,'Units','normalized','HorizontalAlignment','right', ...
        'VerticalAlignment','bottom','FontSize',22,'BackgroundColor','w','Margin',3);
    ax=axes('Parent',fig,'Position',[.12+(col-1)*.43 .11 .36 .30], ...
        'FontSize',22,'LineWidth',2.4,'Box','on','Layer','top');
    histogram(ax,e,errorEdges,'Normalization','probability','FaceColor',colors(col,:),'EdgeColor','none');
    xlim(ax,[errorEdges(1) errorEdges(end)]); ylim(ax,[0 histogramTop]);
    xline(ax,0,'k-','LineWidth',2.4,'FontSize',22);
    xlabel(ax,'GLORYS - GLODAP (^{\circ}C)','FontSize',22);
    h=ylabel(ax,'Fraction of pairs','FontSize',22);
    set(h,'Units','normalized','Position',[-.15 .5 0]);
    text(ax,.03,.96,char('c'+col-1),'Units','normalized','FontSize',26,'FontWeight','bold','VerticalAlignment','top');
end
end
