function outer_ticks(ax,showX,showY)
if ~showX,set(findall(ax,'Tag','m_grid_xticklabel'),'Visible','off');end
if ~showY,set(findall(ax,'Tag','m_grid_yticklabel'),'Visible','off');end
set(findall(ax,'Tag','m_grid_box'),'LineWidth',2.8);
end
