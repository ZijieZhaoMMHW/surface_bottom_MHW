function G=join_cells(data)
%join_cells - Combine rows with the same fields across blocks or ecoregions
s=vertcat(data{:});
names=fieldnames(s);
for i=1:numel(names)
    name=names{i};
    G.(name)=vertcat(s.(name));
end
end
