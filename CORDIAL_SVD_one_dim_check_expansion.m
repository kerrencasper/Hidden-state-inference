
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
% subject 9, 14, bad data, 19 no trialinfo
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

% settings.subjects           = {'08', '09', '10', '11', '13', '14', '15', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '30', '31', '32', '34', '35', '36', '37', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '54', '55', '56', '57'};


settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'RSA_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422/external'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.base_path,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.base_path,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/toolbox'))
settings.colour_scheme_1 = brewermap(30,'RdBu');

% smoothing options
settings.do_smoothdata          = 1; % use matlabs smoothdata function for running average
settings.smooth_win             = .2; % .100, [] running average time window in seconds;

settings.phase_names = {'rev'};

settings.dimensions = {[1,2],[1,3],[2,3]};

%% settings

% data preprocessing
settings.ori_fsample            = 250; % original sample frequency
settings.do_resample            = []; % [] or sample frequency

settings.TOI                    = [-1 4]; % time in trial
settings.timesteps              = .020; % for TFR

settings.FOI       = [3:1:30,40:5:100];
settings.cycles                         = ceil(settings.FOI * 0.5); % ~ 500 ms for each frequency
settings.cycles(settings.cycles < 5)    = 5;
settings.bs_period              = []; % for option 1 above
settings.timesteps              = .020; % for TFR

settings.TFR_padding = ceil(max((1./settings.FOI).*settings.cycles)/2); % to ensure sufficient time for spectral resolution is available

settings.theta     = 3:7;
settings.alphabeta = 8:30;
settings.gamma     = 40:100;

settings.z_score            = 0; % zscore original data
settings.noise_normalise    = 1;
settings.cocktail           = 1;
settings.withinclasscorrect = 0; % subtract within-condition distances from between-condition distances to isolate condition-specific components ( removes signal and noise unrelated to condition differences)

% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};

settings.channels_to_SVD = {'MEG1122+1123','MEG1132+1133','MEG1342+1343','MEG1612+1613','MEG1622+1623',...
    'MEG1632+1633','MEG1642+1643','MEG1722+1723','MEG1822+1823','MEG1832+1833','MEG1922+1923','MEG1942+1943',...
    'MEG2042+2043','MEG2132+2133','MEG2222+2223','MEG2312+2313','MEG2322+2323','MEG2342+2343','MEG2412+2413',...
    'MEG2442+2443','MEG2512+2513','MEG2522+2523','MEG2532+2533','MEG2542+2543','MEG2612+2613','MEG2632+2633','MEG2642+2643'};



numWorkers = 2; %

parpool('local', numWorkers);


perf    = cell(1,numel(settings.subjects));

parfor isubject = 1:numel(settings.subjects)

    % isubject = 15;

    isubject
    tmp         = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    trialinfo   = tmp.data_tmp.trialinfo;
    data_tmp    = tmp.data_tmp;

    if any(settings.do_resample)
        cfg             = [];
        cfg.resamplefs  = settings.do_resample;
        data_tmp        = ft_resampledata(cfg, data_tmp);
    end


    trlinfo = cell2mat(data_tmp.trialinfo);

    % Channel selection

    if settings.pick_channels == 1
        cfg             = [];
        cfg.channel     = {'MEGGRAD'};
        data_tmp            = ft_preprocessing(cfg, data_tmp);

        if settings.combine_planar == 1
            cfg         = [];
            cfg.method  = 'sum';
            data_tmp        = ft_combineplanar(cfg,data_tmp);
        end

    elseif settings.pick_channels == 2
        cfg             = [];
        cfg.channel     = {'MEGMAG'};
        data_tmp            = ft_preprocessing(cfg, data_tmp);
    end

    %% Time-lock data

    cfg             = [];
    cfg.keeptrials  = 'yes';
%     cfg.channel     = setdiff(data_tmp.label, settings.channels_to_SVD);  % exclude frontal channels
%     cfg.channel     = settings.channels_to_SVD;  % exclude frontal channels
    cfg.removemean  = 'no';

    data_tmp    = ft_timelockanalysis(cfg, data_tmp);

    fsample         = round(1/(data_tmp.time(2)-data_tmp.time(1)));

    %% Optional running mean filter

    if ~isempty(settings.smooth_win)
        data_tmp.trial = smoothdata(data_tmp.trial,3,'movmean',settings.smooth_win*fsample);
    end

    %% get reward structure
    % for each trial, get the stimulus that was shown and the reward
    % structure

    reward_structure = [trlinfo.reward_structure];
    reward_structure = strsplit(reward_structure);
    reward_structure(1) = [];

    for itrial = 1:numel(trialinfo)

        which_first_stimulus        = trialinfo{itrial}.which_first_stimulus;
        which_second_stimulus       = trialinfo{itrial}.which_second_stimulus;
        stimulus_numbers_first      = str2double(regexp(which_first_stimulus, '\d+', 'match'));
        stimulus_numbers_second     = str2double(regexp(which_second_stimulus, '\d+', 'match'));

        trialinfo{itrial}.first_stim_identity   = {stimulus_numbers_first};
        trialinfo{itrial}.sec_stim_identity     = {stimulus_numbers_second};

        digits = str2double(regexp(reward_structure{itrial}, '\d', 'match')); % Extract digits
        letters = regexp(reward_structure{itrial}, '[A-Za-z]', 'match'); % Extract letters

        if  numel(digits)<2
            trialinfo{itrial}.dimensions = 1;
            % Create a row cell array
            row_cell = {NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
            end
        elseif numel(digits) ==2
            trialinfo{itrial}.dimensions = 2;
            row_cell = {NaN, '', NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
                if numel(digits) >= 2
                    row_cell{3} = digits(2); % Assign the second digit
                end
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
                if numel(letters) >= 2
                    row_cell{4} = letters{2}; % Assign the second letter
                end
            end
        end
        trialinfo{itrial}.digits = row_cell;

    end

    data_tmp.trialinfo = trialinfo;

    %     %% take only correct trials
    %
    %     trlinfo = cell2mat(data_tmp.trialinfo);
    %
    %     idx = [trlinfo.dimensions] == 3;
    %
    %
    % %     idx = [trlinfo.accuracy]==1;
    %
    %     cfg         = [];
    %     cfg.trials  = idx;
    %     data_tmp        = ft_selectdata(cfg,data_tmp);

    trlinfo = cell2mat(data_tmp.trialinfo);

    %% Do Multivariate noise normalisation

    if settings.noise_normalise == 1

        [nTrials, nChannels, nTimePoints] = size(data_tmp.trial);
        reshaped_data = reshape(permute(data_tmp.trial, [2, 1, 3]), nChannels, []);

        P_shrink = cov1Para(reshaped_data');

        [V, D] = eig(P_shrink);
        P_inv_sqrt = V * diag(1./sqrt(diag(D))) * V';

        for iTrial = 1:nTrials

            data_tmp.trial(iTrial, :, :) = P_inv_sqrt * squeeze(data_tmp.trial(iTrial, :, :));

        end

        reshaped_data = [];

    end

    %% cocktail blank removal

    if settings.cocktail == 1

        mean_pattern = mean(data_tmp.trial, 1);

        data_tmp.trial = bsxfun(@minus, data_tmp.trial, mean_pattern);

    end


    if ~isempty(settings.bs_period)

        % training data
        bl_idx                  = nearest(data_tmp.time,settings.bs_period(1)):nearest(data_tmp.time,settings.bs_period(2));
        bldat                   = mean(data_tmp.trial(:,:,bl_idx),3);
        blmat                   = repmat(bldat,[1 1 size(data_tmp.trial,3)]);
        data_tmp.trial          = data_tmp.trial - blmat;

    end


    %% Optional Zscore data
    if settings.z_score == 1

        data_tmp.trial = zscore(data_tmp.trial)

    end

    % only correct trials
    trlinfo_all = cell2mat(data_tmp.trialinfo);
    
    idx_accuracy = logical([trlinfo_all.accuracy]);

    % only incorrect
    idx_accuracy = idx_accuracy==0;

    cfg         = [];
    cfg.trials  = idx_accuracy;
    data_tmp    = ft_selectdata(cfg, data_tmp);


    fsample = 1/(data_tmp.time(2)-data_tmp.time(1));

    tfr_cfg             = [];
    tfr_cfg.output      = 'pow';
    tfr_cfg.method      = 'wavelet';
    tfr_cfg.taper       = 'hanning';
    tfr_cfg.foi         = settings.FOI;
    tfr_cfg.pad         = 'nextpow2';
    tfr_cfg.width       = settings.cycles;
    tfr_cfg.keeptrials  = 'yes';
    tfr_cfg.polyremoval = 1;
    tfr_cfg.toi         = [-1:(1/fsample)*3:4];
    data                = ft_freqanalysis(tfr_cfg,data_tmp);

    cfg                 = [];
    cfg.baseline        = [-.5 -.1];
    cfg.baselinetype    = 'relchange';
    data                = ft_freqbaseline(cfg,data);


    squared_power   = data.powspctrm.^2;
    log_power       = log(squared_power);

    theta_idx       = find(data.freq >= settings.theta(1) & data.freq <= settings.theta(end));
    alphabeta_idx   = find(data.freq >= settings.alphabeta(1) & data.freq <= settings.alphabeta(end));
    gamma_idx       = find(data.freq >= settings.gamma(1) & data.freq <= settings.gamma(end));

    TOI_idx = nearest(data.time,-1):nearest(data.time,4);

    % Average across frequency bands and z-score
    z_theta     = squeeze(nanmean(zscore(log_power(:,:,theta_idx,TOI_idx), [],4),3));
    z_alphabeta = squeeze(nanmean(zscore(log_power(:,:,alphabeta_idx,TOI_idx), [],4),3));
    z_gamma     = squeeze(nanmean(zscore(log_power(:,:,gamma_idx,TOI_idx), [],4),3));

    z_theta     = reshape(z_theta,[1, size(z_theta)]);
    z_alphabeta = reshape(z_alphabeta,[1, size(z_alphabeta)]);
    z_gamma     = reshape(z_gamma,[1, size(z_gamma)]);

    data.trial = squeeze(mean(cat(1, z_theta,z_alphabeta, z_gamma)));
    %         data_tmp.trial = squeeze(z_alphabeta);
    data.time  = data.time(TOI_idx);

    z_theta         = [];
    z_alphabeta     = [];
    z_gamma         = [];
    log_power       = [];
    squared_power   = [];


    data = rmfield(data,'powspctrm');

    data_tmp = data;

    %%
    %% --------- GET TRIAL INFO ---------

   

    trlinfo_all = cell2mat(data_tmp.trialinfo);


    % Choose one of the two time windows:

%     res_early = run_dimensionality_cvsvd(data_tmp, ...
%         'TimeWindow',[-1.5 0], 'EarlyTrialsMax',2, ...
%         'NBins',3, 'NBins1D',5, 'NBins2D',5, ... % see #2 below
%         'KFolds',5, 'NRepeats',100, 'MinRepsPerCond',3, 'MaxK',25, ...
%         'RunIDField','context_id', 'StrictAttention',true, 'Verbose',true);

    res_early = run_dimensionality_cvsvd(data_tmp, ...
        'TimeWindow',[0 2], 'LateTrialsMin',1,'LateTrialsMax',8, ...
        'NBins',3, 'NBins1D',5, 'NBins2D',5, ... % see #2 below
        'KFolds',3, 'NRepeats',50, 'MinRepsPerCond',3, 'MaxK',25, ...
        'RunIDField','context_id', 'StrictAttention',true, 'Verbose',false);

    res_late  = run_dimensionality_cvsvd(data_tmp, ...
        'TimeWindow',[2.5 4], 'LateTrialsMin',1,'LateTrialsMax',8, ...
        'NBins',3, 'NBins1D',5, 'NBins2D',5, ...
        'KFolds',3, 'NRepeats',50, 'MinRepsPerCond',3, 'MaxK',25, ...
        'RunIDField','context_id', 'StrictAttention',true, 'Verbose',false);

    subj_id = settings.subjects{isubject};

    % helper turns the results struct into a flat table
    T_early = summarize_dimres(res_early, subj_id, 'early');
    T_late  = summarize_dimres(res_late,  subj_id, 'late');


    % (optional) a few permutation tests you care about; add/remove as needed
    do_perm = true;
    if do_perm
        perm_specs = [
            % -------- late window (2.5–4s): 1D blocks (keep as you had)
            struct('subset','1D blocks', 'model','1D','TimeWindow',[0 2], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','1D blocks', 'model','1D','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','non_att_1D_1_5','TimeWindow',[3 3.5], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','non_att_1D_2_5','TimeWindow',[3 3.5], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','2D','TimeWindow',[3 3.5], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','3D_27','TimeWindow',[3 3.5], 'EarlyTrialsMax',[], 'LateTrialsMin',1, 'LateTrialsMax',8)
           
%             % -------- late window (2.5–4s): 2D blocks
%             struct('subset','1D blocks', 'model','1D','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',3, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','non_att_1D_1_5','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',3, 'LateTrialsMax',8)
%             struct('subset','1D blocks', 'model','non_att_1D_2_5','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',3, 'LateTrialsMax',8)
            
            % -------- early window (-1–0s): ALL trials (keep as you had)
%             struct('subset','ALL trials', 'model','1D',    'TimeWindow',[-1 0],  'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',2)
            struct('subset','2D blocks', 'model','1D_axis1','TimeWindow',[0 2], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','2D blocks', 'model','1D_axis1','TimeWindow',[2.5 4], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','2D blocks', 'model','1D_axis2','TimeWindow',[0 2], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','2D blocks', 'model','1D_axis2','TimeWindow',[2.5 4], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','2D blocks', 'model','2D','TimeWindow',[0 2], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
            struct('subset','2D blocks', 'model','2D','TimeWindow',[2.5 4], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',8)
%             struct('subset','ALL trials', 'model','1D_axis2','TimeWindow',[-1.5 0], 'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',2)
%             struct('subset','ALL trials', 'model','2D',    'TimeWindow',[-1 0],  'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',2)
%             struct('subset','ALL trials', 'model','3D_27', 'TimeWindow',[-1 0],  'EarlyTrialsMax',[],  'LateTrialsMin',1, 'LateTrialsMax',2)

%             -------- late window (2.5–4s): ALL trials — focus on axes
%             struct('subset','ALL trials', 'model','1D_axis1','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',3, 'LateTrialsMax',8)
%             struct('subset','ALL trials', 'model','1D_axis2','TimeWindow',[2.5 4], 'EarlyTrialsMax',[], 'LateTrialsMin',3, 'LateTrialsMax',8)
            ];

        perf{isubject}.nulls = struct();
        for ip = 1:numel(perm_specs)
            ps = perm_specs(ip);
            ETM  = getfieldwithdefault(ps,'EarlyTrialsMax',[]);
            LMin = getfieldwithdefault(ps,'LateTrialsMin', []);
            LMax = getfieldwithdefault(ps,'LateTrialsMax', []);

            [pval, r_emp, r_null] = permtest_cvsvd( ...
                data_tmp, [], ...
                'subset',ps.subset, 'model',ps.model, ...
                'TimeWindow',ps.TimeWindow, ...
                'EarlyTrialsMax',ETM, 'LateTrialsMin',LMin, 'LateTrialsMax',LMax, ...
                'NBins',3, 'NBins1D',5, 'NBins2D',5, ...   % <<< enforce 1D=5
                'KFolds',3, 'NRepeats',50, 'MinRepsPerCond',3, ...
                'Permutations',250, ...
                'RunIDField','context_id', ...
                'StrictAttention',true, ...
                'Verbose',false);

            zval = (r_emp - mean(r_null,'omitnan')) / std(r_null,[],'omitnan');

            % attach to the matching row in the late/early table
            stim2_onset = 2.5;                % keep consistent with your analysis code
            midTW = mean(ps.TimeWindow);
            if midTW < stim2_onset
                whichTW = "early";
            else
                whichTW = "late";
            end
            switch whichTW
                case "early"; T = T_early;
                case "late";  T = T_late;
            end
            mrow = strcmp(T.subset, ps.subset) & startsWith(T.model_name, ps.model);
            T.p_perm(mrow) = pval;
            T.z_perm(mrow) = zval;
            
            modelTag  = matlab.lang.makeValidName(ps.model);
            perf{isubject}.nulls.(modelTag) = struct();
            perf{isubject}.nulls.(modelTag) = r_null;
           
            switch whichTW
                case "early"; T_early = T;
                case "late";  T_late  = T;
            end
        end
    end

    % combine this subject’s two windows
    T_subj = [T_early; T_late];
%     T_subj = T_late;
%     T_subj = T_early;

    
perf{isubject}.res_early = res_early;
perf{isubject}.res_late  = res_late;
perf{isubject}.table     = T_subj;

%     perf{isubject} = struct( ...
%         'subject', subj_id, ...
%         'res_late',  res_late, ...
%         'table',     T_subj );

end

delete(gcp);

return


%%
% keep only non-empty cells
good = ~cellfun(@isempty, perf);

% pull each subject's table into a cell array
Tcells = cellfun(@(s) s.table, perf(good), 'UniformOutput', false);

% stack them
allT = vertcat(Tcells{:});   % one long table


den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;

allT.khat_prop = allT.khat ./ den;     % proportion of levels represented


G = groupsummary(allT, {'time_window','subset','model_name'}, 'mean', {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm','nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'});
disp(G(:,{'time_window','subset','model_name','mean_corr','mean_khat','mean_nCondsKept','mean_khat_prop','mean_p_perm','mean_z_perm','mean_nrmse_best','mean_nrmse_khat','mean_ll_best_per_elem','mean_nTrialsUsed'}));


%% do permutation 

% 1D

timeTag   = 'late';
subsetTag = '1D blocks';
modelName = '1D_5';
modelFld  = matlab.lang.makeValidName(modelName);
nPerm     = 1000;

% collect per-subject empirical and nulls
good   = ~cellfun(@isempty, perf);
perfIx = find(good);

r_emp  = [];
nulls  = {};

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical r: filter by time/subset/model in the results table
    m = strcmp(Ti.time_window, timeTag) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

        r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');     % average if multiple rows
        nulls{end+1,1} = perf{s}.nulls.x1D(:);     % <-- r_null vector (no nesting)
    
end


% group statistic: mean across subjects
r_emp_group = mean(r_emp, 'omitnan');

% permutation of group mean (draw one null per subject per perm)
nSub        = numel(r_emp);
rnull_group = nan(1, nPerm);
for b = 1:nPerm
    draw = nan(nSub,1);
    for s = 1:nSub
        rn = nulls{s};
        draw(s) = rn(randi(numel(rn)));
    end
    rnull_group(b) = mean(draw, 'omitnan');
end

mu0 = mean(rnull_group,'omitnan');
z_group = (r_emp_group - mu0) / std(rnull_group,[],'omitnan');

p_group = (sum(abs(rnull_group - mu0) >= abs(r_emp_group - mu0), 'omitnan') + 1) ...
          / (sum(~isnan(rnull_group)) + 1);
fprintf('Group: mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);


% 1D unattend 1
timeTag   = 'late';
subsetTag = '1D blocks';
modelName = 'non_att_1D_1_5';
modelFld  = matlab.lang.makeValidName(modelName);
nPerm     = 1000;

% collect per-subject empirical and nulls
good   = ~cellfun(@isempty, perf);
perfIx = find(good);

r_emp  = [];
nulls  = {};

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical r: filter by time/subset/model in the results table
    m = strcmp(Ti.time_window, timeTag) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

        r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');     % average if multiple rows
        nulls{end+1,1} = perf{s}.nulls.x1D(:);     % <-- r_null vector (no nesting)
    
end


% group statistic: mean across subjects
r_emp_group = mean(r_emp, 'omitnan');

% permutation of group mean (draw one null per subject per perm)
nSub        = numel(r_emp);
rnull_group = nan(1, nPerm);
for b = 1:nPerm
    draw = nan(nSub,1);
    for s = 1:nSub
        rn = nulls{s};
        draw(s) = rn(randi(numel(rn)));
    end
    rnull_group(b) = mean(draw, 'omitnan');
end

mu0 = mean(rnull_group,'omitnan');
z_group = (r_emp_group - mu0) / std(rnull_group,[],'omitnan');

p_group = (sum(abs(rnull_group - mu0) >= abs(r_emp_group - mu0), 'omitnan') + 1) ...
          / (sum(~isnan(rnull_group)) + 1);
fprintf('Group: mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);



% 1D unattend 2
timeTag   = 'late';
subsetTag = '1D blocks';
modelName = 'non_att_1D_2_5';
modelFld  = matlab.lang.makeValidName(modelName);
nPerm     = 1000;

% collect per-subject empirical and nulls
good   = ~cellfun(@isempty, perf);
perfIx = find(good);

r_emp  = [];
nulls  = {};

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical r: filter by time/subset/model in the results table
    m = strcmp(Ti.time_window, timeTag) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

        r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');     % average if multiple rows
        nulls{end+1,1} = perf{s}.nulls.x1D(:);     % <-- r_null vector (no nesting)
    
end


% group statistic: mean across subjects
r_emp_group = mean(r_emp, 'omitnan');

% permutation of group mean (draw one null per subject per perm)
nSub        = numel(r_emp);
rnull_group = nan(1, nPerm);
for b = 1:nPerm
    draw = nan(nSub,1);
    for s = 1:nSub
        rn = nulls{s};
        draw(s) = rn(randi(numel(rn)));
    end
    rnull_group(b) = mean(draw, 'omitnan');
end

mu0 = mean(rnull_group,'omitnan');
z_group = (r_emp_group - mu0) / std(rnull_group,[],'omitnan');

p_group = (sum(abs(rnull_group - mu0) >= abs(r_emp_group - mu0), 'omitnan') + 1) ...
          / (sum(~isnan(rnull_group)) + 1);
fprintf('Group: mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);



%% next summary

% 1D
mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask = logical(mask+mask1);

Tsel = allT(mask, :);

% 2) Identify the subject-ID column name
cand = {'subject','subj','participant','participant_id','ID','id','ppid','pp','Subject'};
subVar = intersect(cand, Tsel.Properties.VariableNames, 'stable');
assert(~isempty(subVar), 'Could not find a subject ID column in allT.');
subVar = subVar{1};

% 3) Select and order columns
colsWanted = {subVar, 'khat', 'corr', 'p_perm', 'z_perm', 'khat_prop'};
missingCols = setdiff(colsWanted, Tsel.Properties.VariableNames);
assert(isempty(missingCols), 'Missing expected column(s): %s', strjoin(missingCols, ', '));

Tout = Tsel(:, colsWanted);

% (Optional) If there are duplicate rows per subject, collapse (mean)
[g, sid] = findgroups(Tout.(subVar));
Tout = table(sid, ...
    splitapply(@mean, Tout.khat,      g), ...
    splitapply(@mean, Tout.corr,      g), ...
    splitapply(@mean, Tout.p_perm,    g), ...
    splitapply(@mean, Tout.z_perm,    g), ...
    splitapply(@mean, Tout.khat_prop, g), ...
    'VariableNames', {subVar,'khat','corr','p_perm','z_perm','khat_prop'});

% 4) Sort by subject ID and show the table
Tout = sortrows(Tout, subVar);


% 5) Also build a numeric matrix (first col = numeric subject ID)
sidRaw = Tout.(subVar);
if iscell(sidRaw), sidRaw = string(sidRaw); end
if isstring(sidRaw) || ischar(sidRaw)
    sidNum = str2double(sidRaw);   % NOTE: leading zeros will be lost (e.g., "08" -> 8)
else
    sidNum = sidRaw;               % already numeric
end

M = [sidNum, Tout.khat, Tout.corr, Tout.p_perm, Tout.z_perm, Tout.khat_prop];

mean_corr = mean(M(:,3));
sem_corr = mean_corr/sqrt(size(M,1))

mean_khat = mean(M(:,2));
sem_khat = mean_khat/sqrt(size(M,1))




% 1D unattended 1
mask = strcmp(allT.time_window, "late") & ...
       strcmp(allT.subset,      "1D blocks") & ...
       strcmp(allT.model_name,  "non_att_1D_1_5");

Tsel = allT(mask, :);

% 2) Identify the subject-ID column name
cand = {'subject','subj','participant','participant_id','ID','id','ppid','pp','Subject'};
subVar = intersect(cand, Tsel.Properties.VariableNames, 'stable');
assert(~isempty(subVar), 'Could not find a subject ID column in allT.');
subVar = subVar{1};

% 3) Select and order columns
colsWanted = {subVar, 'khat', 'corr', 'p_perm', 'z_perm', 'khat_prop'};
missingCols = setdiff(colsWanted, Tsel.Properties.VariableNames);
assert(isempty(missingCols), 'Missing expected column(s): %s', strjoin(missingCols, ', '));

Tout = Tsel(:, colsWanted);

% (Optional) If there are duplicate rows per subject, collapse (mean)
% [g, sid] = findgroups(Tout.(subVar));
% Tout = table(sid, ...
%     splitapply(@mean, Tout.khat,      g), ...
%     splitapply(@mean, Tout.corr,      g), ...
%     splitapply(@mean, Tout.p_perm,    g), ...
%     splitapply(@mean, Tout.z_perm,    g), ...
%     splitapply(@mean, Tout.khat_prop, g), ...
%     'VariableNames', {subVar,'khat','corr','p_perm','z_perm','khat_prop'});

% 4) Sort by subject ID and show the table
Tout = sortrows(Tout, subVar);


% 5) Also build a numeric matrix (first col = numeric subject ID)
sidRaw = Tout.(subVar);
if iscell(sidRaw), sidRaw = string(sidRaw); end
if isstring(sidRaw) || ischar(sidRaw)
    sidNum = str2double(sidRaw);   % NOTE: leading zeros will be lost (e.g., "08" -> 8)
else
    sidNum = sidRaw;               % already numeric
end

M = [sidNum, Tout.khat, Tout.corr, Tout.p_perm, Tout.z_perm, Tout.khat_prop];

mean_corr = mean(M(:,3));
sem_corr = mean_corr/sqrt(size(M,1))

mean_khat = mean(M(:,6));
sem_khat = mean_khat/sqrt(size(M,1))



% 1D unattended 2
mask = strcmp(allT.time_window, "late") & ...
       strcmp(allT.subset,      "1D blocks") & ...
       strcmp(allT.model_name,  "non_att_1D_2_5");

Tsel = allT(mask, :);

% 2) Identify the subject-ID column name
cand = {'subject','subj','participant','participant_id','ID','id','ppid','pp','Subject'};
subVar = intersect(cand, Tsel.Properties.VariableNames, 'stable');
assert(~isempty(subVar), 'Could not find a subject ID column in allT.');
subVar = subVar{1};

% 3) Select and order columns
colsWanted = {subVar, 'khat', 'corr', 'p_perm', 'z_perm', 'khat_prop'};
missingCols = setdiff(colsWanted, Tsel.Properties.VariableNames);
assert(isempty(missingCols), 'Missing expected column(s): %s', strjoin(missingCols, ', '));

Tout = Tsel(:, colsWanted);

% (Optional) If there are duplicate rows per subject, collapse (mean)
% [g, sid] = findgroups(Tout.(subVar));
% Tout = table(sid, ...
%     splitapply(@mean, Tout.khat,      g), ...
%     splitapply(@mean, Tout.corr,      g), ...
%     splitapply(@mean, Tout.p_perm,    g), ...
%     splitapply(@mean, Tout.z_perm,    g), ...
%     splitapply(@mean, Tout.khat_prop, g), ...
%     'VariableNames', {subVar,'khat','corr','p_perm','z_perm','khat_prop'});

% 4) Sort by subject ID and show the table
Tout = sortrows(Tout, subVar);


% 5) Also build a numeric matrix (first col = numeric subject ID)
sidRaw = Tout.(subVar);
if iscell(sidRaw), sidRaw = string(sidRaw); end
if isstring(sidRaw) || ischar(sidRaw)
    sidNum = str2double(sidRaw);   % NOTE: leading zeros will be lost (e.g., "08" -> 8)
else
    sidNum = sidRaw;               % already numeric
end

M = [sidNum, Tout.khat, Tout.corr, Tout.p_perm, Tout.z_perm, Tout.khat_prop];

mean_corr = mean(M(:,3));
sem_corr = mean_corr/sqrt(size(M,1))

mean_khat = mean(M(:,6));
sem_khat = mean_khat/sqrt(size(M,1))


%% decoding

mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask = logical(mask+mask1);

Tsel = allT(mask, :);

% ED    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED    = Tsel.khat;   % or grab your k̂_prop field
Dec   = Tsel.dec_att1D;                             % from decode_attended_1D
Noise = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED, Dec,Noise,'Rows','pairwise', 'Type','Pearson');


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED(randperm(numel(ED))), Dec, Noise, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm = mean(abs(pr_perm) >= abs(pr))



mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  'non_att_1D_1_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  'non_att_1D_1_5');

mask = logical(mask+mask1);

Tsel = allT(mask, :);

ED    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED    = Tsel.khat;   % or grab your k̂_prop field
Dec   = Tsel.dec_unatt1D_1;                             % from decode_attended_1D
Noise = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED, Dec,Noise,'Rows','pairwise', 'Type','Pearson');


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED(randperm(numel(ED))), Dec, Noise, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan');
p_perm = mean(abs(pr_perm) >= abs(pr));




mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  'non_att_1D_2_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  'non_att_1D_2_5');

mask = logical(mask+mask1);

Tsel = allT(mask, :);

ED    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED    = Tsel.khat;   % or grab your k̂_prop field
Dec   = Tsel.dec_unatt1D_2;                             % from decode_attended_1D
Noise = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED, Dec,Noise,'Rows','pairwise', 'Type','Pearson');


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED(randperm(numel(ED))), Dec, Noise, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan');
p_perm = mean(abs(pr_perm) >= abs(pr));


%% LME on 1D_5 vs non_att_1D_1_5 vs non_att_1D_2_5, early vs late (1D blocks only)

T = allT;

% --- keep only 1D blocks and the three 1D models
keepModels = ismember(T.model_name, {'1D_5','non_att_1D_1_5','non_att_1D_2_5'});
T = T( keepModels & strcmp(T.subset,'1D blocks') & ismember(T.time_window,{'early','late'}) , :);

% --- find subject column (adapt if your ID column is named differently)
subjCols = {'subj','subject','participant','ppid','id'};
hasCol = subjCols( ismember(subjCols, T.Properties.VariableNames) );
if isempty(hasCol)
    error('No subject ID column found. Add your subject column name to subjCols.');
end
subjCol = hasCol{1};

% --- factors and reference levels
T.time_window = categorical(T.time_window, {'early','late'});        % early = reference
T.model_name  = categorical(T.model_name,  {'1D_5','non_att_1D_1_5','non_att_1D_2_5'}); % 1D_5 = reference

% --- fit LME on khat (dimensionality)
mdl = fitlme(T, sprintf('khat ~ time_window*model_name + (1 + time_window | %s)', subjCol));

disp(anova(mdl,'DFMethod','Satterthwaite'));
disp(mdl);

%% Extract per-subject vectors for ANOVA (1D blocks; 1D_5 vs non_att_1D_1_5 vs non_att_1D_2_5; early/late)

T = allT;

% --- keep only 1D blocks & models of interest & early/late
keep = strcmp(T.subset,'1D blocks') & ...
       ismember(string(T.model_name), ["1D_5","non_att_1D_1_5","non_att_1D_2_5"]) & ...
       ismember(string(T.time_window), ["early","late"]);
T = T(keep, :);

% --- find subject column name
subjCols = {'subj','subject','participant','ppid','id'};
subjCols = subjCols(ismember(subjCols, T.Properties.VariableNames));
if isempty(subjCols)
    error('No subject ID column found. Add your subject column name to subjCols.');
end
subjCol = subjCols{1};

% --- make sure types are categorical
T.time_window = categorical(string(T.time_window), ["early","late"]);
T.model_name  = categorical(string(T.model_name), ["1D_5","non_att_1D_1_5","non_att_1D_2_5"]);

% If you have multiple rows per subj×time×model, average them
G = groupsummary(T, {subjCol,'time_window','model_name'}, 'mean', {'khat','corr'});

% --- order subjects consistently
subs = unique(G.(subjCol), 'stable');

% helper to grab a vector (khat) for a (time, model), aligned to subject list
grab = @(tw, mn) arrayfun(@(s) ...
    mean(G.mean_khat( G.(subjCol)==s & G.time_window==tw & G.model_name==mn ), 'omitnan'), ...
    subs);



%% 3*2 AONVA

att_early  = grab('early', '1D_5');
att_late   = grab('late',  '1D_5');

non1_early = grab('early', 'non_att_1D_1_5');
non1_late  = grab('late',  'non_att_1D_1_5');

non2_early = grab('early', 'non_att_1D_2_5');
non2_late  = grab('late',  'non_att_1D_2_5');

W = table(subs, att_early, att_late, non1_early, non1_late, non2_early, non2_late, ...
    'VariableNames',{'subj','A_E','A_L','N1_E','N1_L','N2_E','N2_L'});

Within = table( ...
    categorical({'Att';'Att';'Non1';'Non1';'Non2';'Non2'}, {'Att','Non1','Non2'}), ...
    categorical({'Early';'Late';'Early';'Late';'Early';'Late'}, {'Early','Late'}), ...
    'VariableNames', {'Model','Time'});

rm = fitrm(W,'A_E-N2_L ~ 1','WithinDesign',Within);
ran = ranova(rm,'WithinModel','Model*Time'); disp(ran);

% Planned contrasts (paired t-tests on change scores)
d_att = W.A_L - W.A_E;
d_n1  = W.N1_L - W.N1_E;
d_n2  = W.N2_L - W.N2_E;

tt = @(x,tail) ttest(x,0,'Tail',tail);

[~,p_att,~,s]=tt(d_att,'right'); fprintf('Att Δ>0: t(%d)=%.3f, p=%.4g\n',s.df,s.tstat,p_att);
[~,p_n1,~,s ]=tt(d_n1,'left');   fprintf('Non1 Δ<0: t(%d)=%.3f, p=%.4g\n',s.df,s.tstat,p_n1);
[~,p_n2,~,s ]=tt(d_n2,'left');   fprintf('Non2 Δ<0: t(%d)=%.3f, p=%.4g\n',s.df,s.tstat,p_n2);

[~,p_int1,~,s]=ttest(d_att,d_n1,'Tail','right'); fprintf('ΔAtt>ΔNon1: t(%d)=%.3f, p=%.4g\n',s.df,s.tstat,p_int1);
[~,p_int2,~,s]=ttest(d_att,d_n2,'Tail','right'); fprintf('ΔAtt>ΔNon2: t(%d)=%.3f, p=%.4g\n',s.df,s.tstat,p_int2);





%% 2*2 ANOVA

% (If you also want corr, use G.mean_corr similarly.)

% --- build your six vectors (khat)
att_early  = grab('early', '1D_5');
att_late   = grab('late',  '1D_5');

non1_early = grab('early', 'non_att_1D_1_5');
non1_late  = grab('late',  'non_att_1D_1_5');

non2_early = grab('early', 'non_att_1D_2_5');
non2_late  = grab('late',  'non_att_1D_2_5');

non_early_sum = (non1_early+non2_early)/2;
non_late_sum = (non1_late+non2_late)/2;

% Optional sanity check: table preview
checkT = table(subs, att_early, att_late, non1_early, non1_late, non2_early, non2_late);
disp(checkT(1:min(10,height(checkT)), :));

N = numel(att_early);
subj = (1:N)';  % or use your 'subs' vector if you prefer

% Wide table (four repeated measures per subject)
W = table(subj, ...
    att_early, att_late, non_early_sum, non_late_sum, ...
    'VariableNames', {'subj','A_E','A_L','N_E','N_L'});

% Within-design table: factor levels for each of the four measures
Within = table( ...
    categorical({'Attended'; 'Attended'; 'Unattended'; 'Unattended'}, ...
                {'Attended','Unattended'}), ...
    categorical({'Early';    'Late';     'Early';      'Late'     }, ...
                {'Early','Late'}), ...
    'VariableNames', {'Type','Time'});

% Fit repeated-measures model and run ANOVA
rm = fitrm(W, 'A_E-N_L ~ 1', 'WithinDesign', Within);
ran = ranova(rm, 'WithinModel', 'Type*Time');  % Greenhouse–Geisser included

disp(ran);




d_att = W.A_L - W.A_E;
d_non = W.N_L - W.N_E;
[~, p_inter, ~, stats_inter] = ttest(d_att, d_non);
fprintf('Interaction (ΔAtt - ΔNon): t(%d)=%.3f, p=%.4g\n', stats_inter.df, stats_inter.tstat, p_inter);

% 2) Simple effects (directional, if you hypothesised signs):
%    Attended: Late > Early  (expect positive)
[~, p_att, ~, stats_att] = ttest(W.A_L, W.A_E);
fprintf('Attended Late>Early: t(%d)=%.3f, p(one-tail)=%.4g\n', stats_att.df, stats_att.tstat, p_att);

%    Unattended: Late < Early (expect negative)
[~, p_non, ~, stats_non] = ttest(W.N_L, W.N_E);
fprintf('Unattended Late<Early: t(%d)=%.3f, p(one-tail)=%.4g\n', stats_non.df, stats_non.tstat, p_non);




%% NRMSE


% 1D
mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      'ALL trials') & ...
       strcmp(allT.model_name,  '1D_5');

Tsel = allT(mask, :);

Tsel = Tsel.nrmse_best;



mask1 = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      'ALL trials') & ...
       strcmp(allT.model_name,  '2D_9');

Tsel1 = allT(mask1, :);
Tsel1 = Tsel1.nrmse_best;


mask2 = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      'ALL trials') & ...
       strcmp(allT.model_name,  '3D_27');

Tsel2 = allT(mask2, :);
Tsel2 = Tsel2.nrmse_best;


[a,b,c,d] = ttest(Tsel1,Tsel2)
