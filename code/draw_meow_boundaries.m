function handles = draw_meow_boundaries(polylines,width)
% Full original polygon rings; NaNs separate multipart rings/dateline cuts.
if nargin < 2, width = .35; end
handles = gobjects(numel(polylines),1);
for k = 1:numel(polylines)
    line = polylines{k};
    finite_pair = isfinite(line(1:end-1,1)) & isfinite(line(2:end,1));
    changes = abs(diff(line(:,1)));
    assert(all(changes(finite_pair) <= 180),'Unsplit dateline jump');
    handles(k) = m_line(line(:,1),line(:,2),'Color','k', ...
        'LineWidth',width,'Tag','meow_boundary');
end
end
