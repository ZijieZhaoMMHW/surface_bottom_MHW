function combine_regions(folder)
%combine_regions - Assemble all nonempty ecoregions
D=load(fullfile(folder,'domain.mat'));
ix=find(~cellfun(@isempty,D.grid));
data=cell(numel(ix),1);
for k=1:numel(ix)
    i=ix(k);
    a=load(fullfile(folder,sprintf('region_%d.mat',D.code(i))));
    assert(all(a.eco==D.code(i)) && all(ismember(a.grid,D.grid{i})))
    data{k}=a;
end
G=join_cells(data);
assert(numel(unique(G.grid))==numel(G.grid))
save(fullfile(folder,'cells.mat'),'-struct','G','-v7')
area_mean(folder)
end
