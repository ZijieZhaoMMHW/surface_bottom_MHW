function draw_figures(folder,names)
%draw_figures - Plot selected figures at 300 dpi
%  draw_figures('outputs',{'Fig1','Fig2'})
%  Add M_Map and nclCM to the MATLAB path first.

if nargin<2
    names={'Fig1','Fig2','Fig3','Fig4','Fig5','FigS1','FigS2','FigS3','FigS4'};
end
if ischar(names), names={names}; end
out=fullfile(folder,'figures');
if ~isfolder(out), mkdir(out); end
for k=1:numel(names)
    name=names{k};
    fprintf('Drawing %s\n',name)
    switch name
        case 'Fig1'
            f=local_example(load(fullfile(folder,'barents.mat')),load(fullfile(folder,'summary.mat')));
        case 'FigS1'
            f=realm_map(load(fullfile(folder,'maps.mat')));
        case 'FigS2'
            f=shallow_area(load(fullfile(folder,'maps.mat')));
        case 'FigS3'
            f=plot_evaluation(load(fullfile(folder,'evaluation.mat')));
        case {'Fig2','Fig3','Fig4','Fig5','FigS4'}
            f=global_panels(load(fullfile(folder,'maps.mat')),load(fullfile(folder,'summary.mat')),name);
        otherwise
            error('Unknown figure %s',name)
    end
    drawnow
    set(groot,'CurrentFigure',f)
    exportgraphics(gcf,fullfile(out,[name '.png']),'Resolution',300)
    close(f)
end
end
