function fig=shallow_area(S)
% Supplementary Fig. S2
fig = new_figure(22,10);
position = [.035 .19 .93 .78];
cmap = [.84 .84 .84; nclCM('MPL_viridis',5)];
ax = polygon_map(fig,position,S,double(S.support_class),[.5 6.5],cmap);
cb = colorbar(ax,'southoutside');
cb.Position = [.14 .105 .72 .027];
cb.FontName = 'Arial'; cb.FontSize = 22; cb.Ticks = 1:6;
cb.TickLabels = {'0%','>0 to <0.1%','0.1 to <1%','1 to <10%','10 to <50%','50 to 100%'};
cb.TickLabelInterpreter = 'none';
cb.Label.String = 'Shallow marine area / whole modeled marine area (%)';
cb.Label.FontSize = 22; cb.Label.Interpreter = 'none';
ax.Position = position;
assert(numel(findall(fig,'Tag','ecoregion_mean_patch')) == numel(S.polygon_parts));
assert(all(arrayfun(@(h)h.FontSize,findall(fig,'-property','FontSize')) >= 22));
cb.LineWidth=2.2;
end

function ax = polygon_map(fig,position,S,values,limits,cmap)
ax = axes('Parent',fig,'Position',position,'FontName','Arial','FontSize',22, ...
    'SortMethod','childorder');
axes(ax);
m_proj('Equidistant Cylindrical','lon',[0 360],'lat',[-80 90]);
hold(ax,'on');
land_color = [.70 .70 .70];
for part = 1:numel(S.polygon_parts)
    region = S.part_region_index(part);
    xy = S.polygon_parts{part};
    assert(all(abs(diff(xy(:,1))) <= 180));
    [x,y] = m_ll2xy(xy(:,1),xy(:,2),'clip','off');
    value = values(region);
    if isfinite(value)
        h = patch(ax,x,y,value,'FaceColor','flat','CDataMapping','scaled', ...
            'EdgeColor','k','LineWidth',.75);
        assert(isscalar(h.CData) && h.CData == value);
    else
        h = patch(ax,x,y,[.84 .84 .84],'FaceColor',[.84 .84 .84], ...
            'EdgeColor','k','LineWidth',.75);
        assert(isequal(h.FaceColor,[.84 .84 .84]));
    end
    h.Tag = 'ecoregion_mean_patch';
    h.UserData = struct('region_index',double(region),'ecoregion_code',S.ecoregion_code(region), ...
        'plotted_value',double(value),'shallow_grid_count',S.shallow_grid_count(region));
end
m_coast('patch',land_color,'edgecolor','k','linewidth',1.2);
m_grid('xtick',[0 120 240 360],'xticklabels',char('0^{\circ}','120^{\circ}','240^{\circ}','360^{\circ}'), ...
    'ytick',[-60 0 60],'tickdir','out', ...
    'linestyle','none','box','on','backcolor',[.93 .95 .97], ...
    'fontsize',22,'fontname','Arial','linewidth',1.2);
set(findall(ax,'Tag','m_grid_box'),'LineWidth',2.4);
% m_grid moves upper longitude ticks to 60 N when the map includes the pole.
delete(findall(ax,'Tag','m_grid_xticks-upper'));
% Depth sorting can expose coplanar region patches through the land fill.
land = findall(ax,'Tag','m_coast');
uistack(land,'top');
uistack(findall(ax,'Type','line'),'top');
children = ax.Children;
land_positions = find(ismember(children,land));
region_positions = find(ismember(children,findall(ax,'Tag','ecoregion_mean_patch')));
assert(~isempty(land_positions) && max(land_positions)<min(region_positions));
ax.Tag='publication_map';
colormap(ax,cmap); caxis(ax,limits); ax.Position = position;
end


function fig = new_figure(w,h)
fig = figure('Color','w','Position',[40 40 w*100 h*100], ...
    'Renderer','painters','Visible','off','InvertHardcopy','off', ...
    'DefaultTextFontName','Arial','DefaultAxesFontName','Arial', ...
    'DefaultTextFontSize',22,'DefaultAxesFontSize',22);
set(fig,'PaperUnits','inches','PaperPosition',[0 0 w h],'PaperSize',[w h]);
end
