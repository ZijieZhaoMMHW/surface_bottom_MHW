function fig=realm_map(S)
% Supplementary Fig. S1
font_size = 22;
fig = figure('Color','w','Units','inches','Position',[.4 .4 18 11], ...
    'Visible','off','Renderer','painters','InvertHardcopy','off', ...
    'DefaultTextFontName','Arial','DefaultAxesFontName','Arial', ...
    'DefaultTextFontSize',font_size,'DefaultAxesFontSize',font_size);
ax = axes('Parent',fig,'Position',[.045 .28 .93 .69], ...
    'SortMethod','childorder','FontSize',font_size);
axes(ax);
m_proj('Equidistant Cylindrical','lon',[0 360],'lat',[-80 90]);
hold(ax,'on');
assert(numel(S.ecoregion_code)==232 && sum(S.realm_ecoregion_count)==232);
assert(sum(S.realm_included_ecoregion_count)==229);
for part = 1:numel(S.polygon_parts)
    region = double(S.part_region_index(part));
    realm = double(S.ecoregion_realm_code(region));
    xy = S.polygon_parts{part};
    assert(all(abs(diff(xy(:,1)))<=180));
    [x,y] = m_ll2xy(xy(:,1),xy(:,2),'clip','off');
    h = patch(ax,x,y,S.realm_colors_rgb(realm,:), ...
        'FaceColor',S.realm_colors_rgb(realm,:),'EdgeColor','k','LineWidth',.75);
    h.Tag = 'ecoregion_realm_patch';
    h.UserData = struct('ecoregion_code',S.ecoregion_code(region),'realm_code',realm);
end
m_coast('patch',[.7 .7 .7],'edgecolor','k','linewidth',1.2);
m_grid('xtick',[0 120 240 360], ...
    'xticklabels',char('0^{\circ}','120^{\circ}','240^{\circ}','360^{\circ}'), ...
    'ytick',[-60 0 60],'tickdir','out','linestyle','none','box','on', ...
    'backcolor',[.93 .95 .97],'fontsize',font_size,'fontname','Arial','linewidth',1.2);
set(findall(ax,'Tag','m_grid_box'),'LineWidth',2.4);
delete(findall(ax,'Tag','m_grid_xticks-upper'));
land = findall(ax,'Tag','m_coast');
uistack(land,'top');
uistack(findall(ax,'Type','line'),'top');
children = ax.Children;
assert(max(find(ismember(children,land))) < ...
    min(find(ismember(children,findall(ax,'Tag','ecoregion_realm_patch')))));
set(ax,'LineWidth',2.4,'XColor','k','YColor','k');

handles = gobjects(12,1);
labels = cell(12,1);
for k = 1:12
    handles(k) = patch(ax,nan,nan,S.realm_colors_rgb(k,:), ...
        'FaceColor',S.realm_colors_rgb(k,:),'EdgeColor','k','LineWidth',1.2);
    labels{k} = sprintf('%s (n = %d)',S.realm_abbreviation{k},S.realm_ecoregion_count(k));
end
lg = legend(ax,handles,labels,'NumColumns',4,'FontSize',font_size, ...
    'FontName','Arial','Interpreter','none','Box','off');
lg.Units = 'normalized'; lg.Position = [.08 .045 .84 .18];
ax.Position = [.045 .28 .93 .69];
assert(numel(findall(ax,'Tag','ecoregion_realm_patch'))==numel(S.polygon_parts));
end
