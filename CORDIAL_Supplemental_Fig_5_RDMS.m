clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

% 34, 40, 56 doesn't work (participant 27, 33, 49)
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'RSA_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422/external'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.base_path,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.base_path,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/toolbox'))
settings.colour_scheme_1 = brewermap(100,'RdBu');


%%
figure('units','normalized','outerposition',[0 0 1 1]);

% Supplementary Figure: all 1D model RDMs
% Rows = models
% Columns = relevant dimension

load dsm_1D_models

model_list = { ...
    'linear', ...
    'extreme_expanded', ...
    'extreme_vs_middle', ...
    'salience_U', ...
    'centre_vs_edge'};

model_titles = { ...
    'Linear', ...
    'Extreme expanded', ...
    'Extreme vs middle', ...
    'Salience U', ...
    'Centre vs edge'};

dim_titles_1D = { ...
    'Relevant dim 1', ...
    'Relevant dim 2', ...
    'Relevant dim 3'};

tick_idx = [1 26 51 76 101];
tick_lab = {'111','211','311','411','511'};


nRows = 3;   % dimensions
nCols = 5;   % models

for idim = 1:3

    for imodel = 1:numel(model_list)

        subplot(nRows,nCols,(idim-1)*nCols + imodel)

        model_name = model_list{imodel};

        A = dsm_1D_models.(model_name){idim};
        n = size(A,1);

        [i,j] = ndgrid(1:n,1:n);
        A(i+j > n+1) = NaN;

        imagesc(A,'AlphaData',~isnan(A));
        set(gca,'YDir','normal');

        xticks(tick_idx);
        yticks(tick_idx);

        if idim ~= nRows
            xticklabels([]);
        else
            xticklabels(tick_lab);
            xtickangle(90);
        end

        if imodel ~= 1
            yticklabels([]);
        else
            yticklabels(tick_lab);
        end

        if idim == 1
            title(model_titles{imodel}, ...
                'FontSize',20,'FontName','Arial');
        end

        if imodel == 1
            ylabel(sprintf('Relevant dim %d',idim), ...
                'FontSize',20,'FontName','Arial');
        end

        axis square
        box off
        set(gca,'FontSize',20,'FontName','Arial')


    end
    colormap(settings.colour_scheme_1);
end

cb = colorbar('Position',[.93 .12 .015 .78]);
ylabel(cb,'Model dissimilarity');

sgtitle('One-dimensional model RDMs','FontSize',20,'FontName','Arial');

set(gca,'FontSize',20,'FontName','Arial')



%% Supplementary Figure: all 2D model RDMs
% Rows = models
% Columns = relevant dimension pair

load dsm_2D_models

model_list = { ...
    'linear', ...
    'extreme_expanded', ...
    'extreme_vs_middle', ...
    'salience_U', ...
    'centre_vs_edge'};

model_titles = { ...
    'Linear', ...
    'Extreme expanded', ...
    'Extreme vs middle', ...
    'Salience U', ...
    'Centre vs edge'};

tick_idx = [1 26 51 76 101];
tick_lab = {'111','211','311','411','511'};


figure('units','normalized','outerposition',[0 0 1 1]);

nRows = 3;   % dimension pairs
nCols = 5;   % models

dim_titles_2D = { ...
    'Relevant dims 1+2', ...
    'Relevant dims 1+3', ...
    'Relevant dims 2+3'};

for idim = 1:3

    for imodel = 1:numel(model_list)

        subplot(nRows,nCols,(idim-1)*nCols + imodel)

        model_name = model_list{imodel};

        A = dsm_2D_models.(model_name){idim};

        n = size(A,1);

        [i,j] = ndgrid(1:n,1:n);
        A(i+j > n+1) = NaN;

        imagesc(A,'AlphaData',~isnan(A));
        set(gca,'YDir','normal');

        xticks(tick_idx);
        yticks(tick_idx);

        if idim ~= nRows
            xticklabels([]);
        else
            xticklabels(tick_lab);
            xtickangle(90);
        end

        if imodel ~= 1
            yticklabels([]);
        else
            yticklabels(tick_lab);
        end

        if idim == 1
            title(model_titles{imodel}, ...
                'FontSize',20,'FontName','Arial');
        end

        if imodel == 1
            ylabel(dim_titles_2D{idim}, ...
                'FontSize',20,'FontName','Arial');
        end

        
        box off

        set(gca,...
            'TickDir','out',...
            'FontSize',20,...
            'FontName','Arial')

        colormap(settings.colour_scheme_1)

    end
end

cb = colorbar('Position',[.93 .12 .015 .78]);
ylabel(cb,'Model dissimilarity');

sgtitle('Two-dimensional model RDMs',...
    'FontSize',20,...
    'FontName','Arial');