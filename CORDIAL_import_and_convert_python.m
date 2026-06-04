
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422/external'))

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/'; 
% subject 18 difference data and trialinfo (April 2024)

% broken subjects 25, 26, 31, 32, 33, 34, 35
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34'};
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55'};

settings.subjects           = {'57'};



for isubject = 1:numel(settings.subjects)

    filename = ['/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_Python/preprocessed/',sprintf('co%sa/co%sa_rev_epoched.fif',settings.subjects{isubject},settings.subjects{isubject})];

    cfg             = [];
    cfg.datafile    = filename;
    data_tmp        = ft_preprocessing(cfg);

    filename = sprintf('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_Python/preprocessed/co%sa/co%sa_rev_epoched-1.fif', settings.subjects{isubject}, settings.subjects{isubject});

    if exist(filename, 'file')

        cfg             = [];
        cfg.datafile    = filename;
        data_tmp_2  = ft_preprocessing(cfg);

        cfg         = [];
        data_tmp    =  ft_appenddata(cfg, data_tmp, data_tmp_2);

    end

    cfg = [];
    cfg.resamplefs = 250;
    data_tmp = ft_resampledata(cfg, data_tmp);

    metadata_tmp = load(['/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_Python/preprocessed/',sprintf('co%sa/metadata_co%s.mat',settings.subjects{isubject}, settings.subjects{isubject})]);

    metadata = metadata_tmp.metadata;

    data_tmp.trialinfo = metadata;

    trialinfo = data_tmp.trialinfo;
   
    % add names of columns in trialinfo
    a = load('column_names.mat');
    column_names = a.column_names;

    num_trials = size(trialinfo,1);
    tmp = cell(size(trialinfo,1),1);
    % Loop through each entry (trial)
    for ientry = 1:num_trials
        % Initialize a new trialinfo structure for the current entry
        tmp{ientry,1} = struct();

        % Loop through each column name
        for icolumn = 1:numel(column_names)
            % Get the column name
            column_name = column_names{icolumn};

            % Preprocess column name to ensure it's a valid field name
            % Replace spaces with underscores
            column_name = strrep(column_name,' ', '');

            % Extract the corresponding column data
            column_data = trialinfo{ientry, icolumn};

            % Assign the column data to the trialinfo structure with the column name as the field name
            tmp{ientry,1}.(column_name) = column_data;
        end
    end
    data_tmp.trialinfo = [];
    data_tmp.trialinfo = tmp;
    
    cfg             = [];
    cfg.keeptrials  = 'yes';
    cfg.removemean  = 'no';
    
    data_tmp    = ft_timelockanalysis(cfg, data_tmp);
  

    filename = fullfile('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/preprocessed/', sprintf('epoched_data_%s.mat', settings.subjects{isubject}));

    % Save the data to the file
    save(filename, 'data_tmp', '-v7.3');

    clearvars -except settings isubject
end
 
    

 