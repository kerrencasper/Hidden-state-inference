
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
% 34, 40, 56 doesn't work for eye-tracking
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
settings.bs_period              = [-.5 -.1]; % for option 1 above
settings.timesteps              = .020; % for TFR

settings.TFR_padding = ceil(max((1./settings.FOI).*settings.cycles)/2); % to ensure sufficient time for spectral resolution is available

settings.theta     = 3:7;
settings.alphabeta = 8:30;
settings.gamma     = 40:100;

settings.z_score            = 0; % zscore original data
settings.noise_normalise    = 1;
settings.cocktail           = 1;
settings.withinclasscorrect = 0; % subtract within-condition distances from between-condition distances to isolate condition-specific components ( removes signal and noise unrelated to condition differences)

%% settings pca

settings.smooth_before_dim      = 1; % smooth Nans before doing dim reduction
settings.nu_time_points         = 200; % time of sliding window in ms
settings.prc_overlap            = .8; % perceptage overlap sliding window

settings.euc_man = 1; %1 == euclidean distance, 2 == manhattan distance


% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};

perf    = cell(1,numel(settings.subjects));

numWorkers = 5; %

parpool('local', numWorkers);


parfor isubject = 1:numel(settings.subjects)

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

    trlinfo = cell2mat(data_tmp.trialinfo);

    %% just take trials for 2D
    idx = [trlinfo.dimensions]==2;

    cfg         = [];
    cfg.trials  = idx;
    data_tmp        = ft_selectdata(cfg,data_tmp);

    trlinfo = cell2mat(data_tmp.trialinfo);

    nitems = size(data_tmp.trial,1);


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

    end

    %% cocktail blank removal

    if settings.cocktail == 1

        mean_pattern = mean(data_tmp.trial, 1);

        data_tmp.trial = bsxfun(@minus, data_tmp.trial, mean_pattern);

    end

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
    tfr_cfg.toi         = [-.5:(1/fsample)*3:4];
    data_tmp            = ft_freqanalysis(tfr_cfg,data_tmp);

    cfg                 = [];
    cfg.baseline        = [-.5 -.1];
    cfg.baselinetype    = 'db';
    data_tmp                = ft_freqbaseline(cfg,data_tmp);


    log_power = data_tmp.powspctrm;   % trials x chan x freq x time

    % z-score continuous-time log power for each trial/channel/frequency
    z_power = zscore(log_power, [], 4);

    bin_width = 0.5;
    bin_step  = 0.01;

    bin_ends = -.5:bin_step:4;
    n_bins = numel(bin_ends);

    band_power = nan(size(z_power,1), size(z_power,2), 3, n_bins);

    bands = {
        settings.theta
        settings.alphabeta
        settings.gamma
        };

    for b = 1:3
        f_idx = data_tmp.freq >= bands{b}(1) & data_tmp.freq <= bands{b}(end);

        for t = 1:n_bins
            time_idx = data_tmp.time > bin_ends(t)-bin_width & ...
                data_tmp.time <= bin_ends(t);

            tmp = z_power(:,:,f_idx,time_idx);

            % average over time epoch, then frequency band
            band_power(:,:,b,t) = squeeze(nanmean(nanmean(tmp,4),3));
        end
    end

    data_tmp.trial = squeeze(mean(band_power,3));
    data_tmp.time = bin_ends;
    data_tmp = rmfield(data_tmp,'powspctrm');

    HSI_model = load('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/computational_modelling/perf_HSI_action_all')

    HSI_ppp = HSI_model.perf_HSI{isubject};



    for iconditions = 1:2

        if iconditions == 1 % Only take correct trials

            idx = [trlinfo.accuracy]==1;

            cfg         = [];
            cfg.trials  = idx;
            data        = ft_selectdata(cfg,data_tmp);


            trlinfo = cell2mat(data.trialinfo);

            nitems = size(data.trial,1);

        elseif iconditions == 2 % Only take incorrect trials

            trlinfo = cell2mat(data_tmp.trialinfo);

            idx = [trlinfo.accuracy]==0;

            cfg         = [];
            cfg.trials  = idx;
            data        = ft_selectdata(cfg,data_tmp);

            trlinfo = cell2mat(data.trialinfo);

            nitems = size(data.trial,1);

        end

        if iconditions == 1
            perf{isubject}.correct.RT = [trlinfo.reaction_time];
        elseif iconditions == 2
            perf{isubject}.incorrect.RT = [trlinfo.reaction_time];
        end
        %% Now split the data on the different dimensions and make a dsm for each dimension separately

        reward_structure = [trlinfo.reward_structure];
        reward_structure = strsplit(reward_structure);
        reward_structure(1) = [];

        [unique_rew,~] = unique(reward_structure);

        for irew = 1:2
            rew_str_tmp = strcmp(reward_structure,unique_rew{irew});

            cfg         = [];
            cfg.trials  = rew_str_tmp;
            data_rew     = ft_selectdata(cfg,data);

            trlinfo = cell2mat(data_rew.trialinfo);

            nitems = size(data_rew.trial,1);


            %% Create RDMS for neural data
            % now I want to take the data, for each channel and each time point and
            % take the distance from cue onset (time 0) with second cue onset (time 2.5)
            % this gives me similarity matrix for each channel.  But I want to do
            % this in a sliding window approach. For first cue to fixation cross I
            % have 2 seconds, whereas for second onset to end of trial I have 1.5
            % sec.

            %% Create channel-level neural RDMs using temporal response patterns
            % This keeps the analysis channelwise, but each distance is computed between
            % temporal patterns within a sliding window rather than between scalar means.

            TOI_start_first_stim_onset  = nearest(data_rew.time,.25);
            TOI_end_first_stim_onset    = nearest(data_rew.time,.5);
            TOI_start_sec_stim_onset    = nearest(data_rew.time,2.5);
            TOI_end_sec_stim_onset      = nearest(data_rew.time,4);

            fs = 1/(data_rew.time(2)-data_rew.time(1));

            chunk_size   = round(settings.nu_time_points/((1/fs)*1000));
            overlap_size = round(chunk_size * settings.prc_overlap);
            step_size    = chunk_size - overlap_size;

            first_idx = TOI_start_first_stim_onset:TOI_end_first_stim_onset;
            sec_idx   = TOI_start_sec_stim_onset:TOI_end_sec_stim_onset;

            num_chunks_first = floor((numel(first_idx) - chunk_size) / step_size) + 1;
            num_chunks_sec   = floor((numel(sec_idx)   - chunk_size) / step_size) + 1;

            TOI_data_first = nan(1,num_chunks_first);
            TOI_data_sec   = nan(1,num_chunks_sec);

            for ichunk = 1:num_chunks_first
                start_idx = first_idx(1) + (ichunk-1)*step_size;
                end_idx   = start_idx + chunk_size - 1;
                TOI_data_first(ichunk) = mean(data_rew.time(start_idx:end_idx));
            end

            for ichunk = 1:num_chunks_sec
                start_idx = sec_idx(1) + (ichunk-1)*step_size;
                end_idx   = start_idx + chunk_size - 1;
                TOI_data_sec(ichunk) = mean(data_rew.time(start_idx:end_idx));
            end

            % -------------------------------------------------------------------------
            % Stimulus labels: 125 possible stimuli in 5 x 5 x 5 space
            % -------------------------------------------------------------------------
            dimensions = [5, 5, 5];

            stim_labels = {};
            for i = 1:dimensions(1)
                for j = 1:dimensions(2)
                    for k = 1:dimensions(3)
                        stim_labels{end+1} = sprintf('%d,%d,%d', i, j, k);
                    end
                end
            end

            nStim = numel(stim_labels);

            first_stim  = [trlinfo.first_stim_identity];
            second_stim = [trlinfo.sec_stim_identity];

            first_idx_stim  = nan(nitems,1);
            second_idx_stim = nan(nitems,1);

            for itrial = 1:nitems

                first_tmp = first_stim{itrial};
                first_str = sprintf('%d,%d,%d', first_tmp(1), first_tmp(2), first_tmp(3));

                second_tmp = second_stim{itrial};
                second_str = sprintf('%d,%d,%d', second_tmp(1), second_tmp(2), second_tmp(3));

                first_idx_stim(itrial)  = find(strcmp(stim_labels, first_str));
                second_idx_stim(itrial) = find(strcmp(stim_labels, second_str));
            end

            %% Load alternative 2D model RDMs

            dsm_temporary = load('dsm_2D_models.mat');
            dsm_2D_models = dsm_temporary.dsm_2D_models;
            model_names   = dsm_temporary.model_names;

            % Find attended 2D dimension for this reward structure
            att_tmp = unique_rew{irew};
            digits = regexp(att_tmp, '\d', 'match');
            digits = str2double(digits);

            matching_indices = [];
            for i = 1:numel(settings.dimensions)
                if all(ismember(settings.dimensions{i}, digits))
                    matching_indices = i;
                end
            end

            if isempty(matching_indices)
                error('Could not find matching 2D model RDM for reward structure %s', att_tmp);
            end

            offdiag = ~eye(nStim);
            offdiag_vec = offdiag(:);

            nChan = size(data_rew.trial,2);


            %% Get HSI variables for this reward-specific subset

            trlidx = ismember(1:351,[trlinfo.number_trial]);

            PE_model      = abs(HSI_ppp.pred_error(trlidx));
            entropy_model = HSI_ppp.entropy(trlidx);
            belief_model  = HSI_ppp.beliefs(trlidx)';

            belief_use  = belief_model(:);
            entropy_use = entropy_model(:);
            PE_use      = PE_model(:);
            PE_lag_use  = [NaN; PE_use(1:end-1)];

            %% Build neural RDMs once + compute 2D expansion beta + HSI modulation

            neural_vec_all = nan(nStim*nStim, nChan, num_chunks_sec);
            expansion_beta_attend = nan(nChan, num_chunks_first, num_chunks_sec);

            nPred = 9;
            hsi_beta_attend = nan(nChan, num_chunks_first, num_chunks_sec, nPred);

            % The two attended dimensions for this reward structure
            attend_dims = settings.dimensions{matching_indices};

            % Linear 2D distance per trial
            model_dist_trial_linear = nan(nitems,1);

            for itrial = 1:nitems
                first_tmp  = first_stim{itrial};
                second_tmp = second_stim{itrial};

                first_coord  = first_tmp(attend_dims);
                second_coord = second_tmp(attend_dims);

                model_dist_trial_linear(itrial) = pdist([first_coord; second_coord], 'euclidean');
            end

            % Extreme-expanded 2D distance per trial, from actual model RDM
            rdm_extreme = dsm_2D_models.extreme_expanded{1,matching_indices};

            model_dist_trial_extreme = nan(nitems,1);

            for itrial = 1:nitems
                iStim = first_idx_stim(itrial);
                jStim = second_idx_stim(itrial);

                model_dist_trial_extreme(itrial) = rdm_extreme(iStim,jStim);
            end

            for ichunk2 = 1:num_chunks_sec

                fprintf('Building neural RDMs for condition %d, reward %d, late chunk %d/%d\n', ...
                    iconditions, irew, ichunk2, num_chunks_sec);

                neural_rdm_firstavg = nan(num_chunks_first, nStim, nStim, nChan);

                for ichunk1 = 1:num_chunks_first

                    first_start = first_idx(1) + (ichunk1-1)*step_size;
                    first_end   = first_start + chunk_size - 1;

                    sec_start = sec_idx(1) + (ichunk2-1)*step_size;
                    sec_end   = sec_start + chunk_size - 1;

                    % trials x channels x time
                    X_first = data_rew.trial(:,:,first_start:first_end);
                    X_sec   = data_rew.trial(:,:,sec_start:sec_end);

                    % demean over time
                    Xf = X_first - mean(X_first,3,'omitnan');
                    Ys = X_sec   - mean(X_sec,3,'omitnan');

                    % Pearson correlation over time, vectorised over trials/channels
                    num = sum(Xf .* Ys, 3, 'omitnan');
                    den = sqrt(sum(Xf.^2,3,'omitnan') .* sum(Ys.^2,3,'omitnan'));

                    r = num ./ den;
                    dist_trial_chan = 1 - r;   % trials x channels

                    % ------------------------------------------------------------
                    % Plain 2D expansion slope: linear distance
                    % neural distance ~ linear 2D model distance
                    % ------------------------------------------------------------
                    for ichannel = 1:nChan

                        y = dist_trial_chan(:,ichannel);
                        x = model_dist_trial_linear(:);

                        valid = ~isnan(x) & ~isnan(y);

                        if sum(valid) > 4
                            mdl = fitlm(x(valid), y(valid));
                            expansion_beta_attend(ichannel,ichunk1,ichunk2) = ...
                                mdl.Coefficients.Estimate(2);
                        end
                    end

                    % ------------------------------------------------------------
                    % HSI-modulated expansion regression: extreme-expanded distance
                    %
                    % Predictors:
                    % 1 = model distance
                    % 2 = belief
                    % 3 = entropy
                    % 4 = PE
                    % 5 = PE previous trial
                    % 6 = model distance x belief
                    % 7 = model distance x entropy
                    % 8 = model distance x PE
                    % 9 = model distance x previous-trial PE
                    % ------------------------------------------------------------

                    md     = zscore(model_dist_trial_extreme, 0, 'omitnan');
                    bl     = zscore(belief_use, 0, 'omitnan');
                    en     = zscore(entropy_use, 0, 'omitnan');
                    pe_    = zscore(PE_use, 0, 'omitnan');
                    pe_lag = zscore(PE_lag_use, 0, 'omitnan');

                    Xhsi = [
                        md, ...
                        bl, ...
                        en, ...
                        pe_, ...
                        pe_lag, ...
                        md .* bl, ...
                        md .* en, ...
                        md .* pe_, ...
                        md .* pe_lag
                        ];

                    for ichannel = 1:nChan

                        y = dist_trial_chan(:,ichannel);

                        valid = ~isnan(y) & all(~isnan(Xhsi),2);

                        if sum(valid) > 4
                            mdl = fitlm(Xhsi(valid,:), y(valid));

                            hsi_beta_attend(ichannel,ichunk1,ichunk2,:) = ...
                                mdl.Coefficients.Estimate(2:end);
                        end
                    end

                    % ------------------------------------------------------------
                    % Build neural RDM for RSA
                    % ------------------------------------------------------------
                    for ichannel = 1:nChan

                        vals = dist_trial_chan(:,ichannel);
                        valid_trials = ~isnan(vals);

                        neural_rdm = accumarray( ...
                            [first_idx_stim(valid_trials), second_idx_stim(valid_trials)], ...
                            vals(valid_trials), ...
                            [nStim nStim], ...
                            @mean, ...
                            NaN);

                        neural_rdm_firstavg(ichunk1,:,:,ichannel) = neural_rdm;
                    end
                end

                % Average neural RDM across first-stimulus chunks for this late chunk
                neural_rdm_mean = squeeze(mean(neural_rdm_firstavg,1,'omitnan'));

                for ichannel = 1:nChan
                    tmp = neural_rdm_mean(:,:,ichannel);
                    neural_vec_all(:,ichannel,ichunk2) = tmp(:);
                end
            end

            % Average betas across first-stimulus chunks
            expansion_beta_attend_avg = squeeze(mean(expansion_beta_attend, 2, 'omitnan'));
            % channels x second-stimulus-time

            hsi_beta_attend_avg = squeeze(mean(hsi_beta_attend, 2, 'omitnan'));
            % channels x second-stimulus-time x predictors
            %% Correlate same neural RDMs with all alternative 2D model RDMs

            for imodel = 1:numel(model_names)

                model_name = model_names{imodel};

                fprintf('Running 2D RSA model: %s\n', model_name);

                rdm_model = dsm_2D_models.(model_name){1,matching_indices};
                model_vec = rdm_model(:);

                rho_chan = nan(nChan, num_chunks_sec);
                p_chan   = nan(nChan, num_chunks_sec);

                for ichannel = 1:nChan
                    for ichunk2 = 1:num_chunks_sec

                        neural_vec = neural_vec_all(:,ichannel,ichunk2);

                        valid = offdiag_vec & ~isnan(model_vec) & ~isnan(neural_vec);

                        if sum(valid) > 4
                            [rho_tmp, p_tmp] = corr(model_vec(valid), neural_vec(valid), ...
                                'type','Spearman', ...
                                'rows','complete');

                            rho_chan(ichannel,ichunk2) = rho_tmp;
                            p_chan(ichannel,ichunk2)   = p_tmp;
                        end
                    end
                end

                %% Store by model name and reward structure

                if iconditions == 1

                    if irew == 1
                        perf{isubject}.correct.models.(model_name).attend_1.accuracy = rho_chan;
                        perf{isubject}.correct.models.(model_name).attend_1.trl      = trlinfo;
                        perf{isubject}.correct.expansion_beta.attend_1 = expansion_beta_attend_avg;
                        perf{isubject}.correct.expansion_beta.attend_1 = expansion_beta_attend_avg;
                        perf{isubject}.correct.hsi_expansion_beta.attend_1 = hsi_beta_attend_avg;
                    elseif irew == 2
                        perf{isubject}.correct.models.(model_name).attend_2.accuracy = rho_chan;
                        perf{isubject}.correct.models.(model_name).attend_2.trl      = trlinfo;
                        perf{isubject}.correct.expansion_beta.attend_2 = expansion_beta_attend_avg;
                        perf{isubject}.correct.expansion_beta.attend_2 = expansion_beta_attend_avg;
                        perf{isubject}.correct.hsi_expansion_beta.attend_2 = hsi_beta_attend_avg;
                    end

                elseif iconditions == 2

                    if irew == 1
                        perf{isubject}.incorrect.models.(model_name).attend_1.accuracy = rho_chan;
                        perf{isubject}.incorrect.models.(model_name).attend_1.trl      = trlinfo;
                        perf{isubject}.incorrect.expansion_beta.attend_1 = expansion_beta_attend_avg;
                        perf{isubject}.incorrect.expansion_beta.attend_1 = expansion_beta_attend_avg;
                        perf{isubject}.incorrect.hsi_expansion_beta.attend_1 = hsi_beta_attend_avg;
                    elseif irew == 2
                        perf{isubject}.incorrect.models.(model_name).attend_2.accuracy = rho_chan;
                        perf{isubject}.incorrect.models.(model_name).attend_2.trl      = trlinfo;
                        perf{isubject}.incorrect.expansion_beta.attend_2 = expansion_beta_attend_avg;
                        perf{isubject}.incorrect.expansion_beta.attend_2 = expansion_beta_attend_avg;
                        perf{isubject}.incorrect.hsi_expansion_beta.attend_2 = hsi_beta_attend_avg;
                    end
                end
            end


        end
    end

    perf{isubject}.correct.expansion_beta.accuracy = ...
        (perf{isubject}.correct.expansion_beta.attend_1 + ...
        perf{isubject}.correct.expansion_beta.attend_2) ./ 2;

    perf{isubject}.incorrect.expansion_beta.accuracy = ...
        (perf{isubject}.incorrect.expansion_beta.attend_1 + ...
        perf{isubject}.incorrect.expansion_beta.attend_2) ./ 2;

    perf{isubject}.correct.hsi_expansion_beta.accuracy = ...
        (perf{isubject}.correct.hsi_expansion_beta.attend_1 + ...
        perf{isubject}.correct.hsi_expansion_beta.attend_2) ./ 2;

    perf{isubject}.incorrect.hsi_expansion_beta.accuracy = ...
        (perf{isubject}.incorrect.hsi_expansion_beta.attend_1 + ...
        perf{isubject}.incorrect.hsi_expansion_beta.attend_2) ./ 2;

    for imodel = 1:numel(model_names)

        model_name = model_names{imodel};

        perf{isubject}.correct.models.(model_name).accuracy = ...
            (perf{isubject}.correct.models.(model_name).attend_1.accuracy + ...
            perf{isubject}.correct.models.(model_name).attend_2.accuracy) ./ 2;

        perf{isubject}.incorrect.models.(model_name).accuracy = ...
            (perf{isubject}.incorrect.models.(model_name).attend_1.accuracy + ...
            perf{isubject}.incorrect.models.(model_name).attend_2.accuracy) ./ 2;
    end
    %     clearvars -except perf settings isubject

end

delete(gcp);
return

%%

numParticipants = size(perf, 2);
participant_RT = cell(1, numParticipants);
participant_RT_incorr = cell(1, numParticipants);

for participant = 1:numParticipants
    participant_RT{participant} = arrayfun(@(x) x.RT, perf{1, participant}.correct, 'UniformOutput', false);
    participant_RT_incorr{participant} = arrayfun(@(x) x.RT, perf{1, participant}.incorrect, 'UniformOutput', false);
end
RT_correct = cellfun(@mean, participant_RT);
RT_incorrect = cellfun(@mean, participant_RT_incorr);


filename    = 'neuromag306cmb.lay';
cfg         = [];
cfg.layout  = filename;
layout      = ft_prepare_layout(cfg);



chann_idx = ismember(layout.label,settings.frontal_channel);


% Filter the layout
filtered_layout = layout;
filtered_layout.pos = layout.pos(chann_idx, :);
filtered_layout.width = layout.width(chann_idx);
filtered_layout.height = layout.height(chann_idx);
filtered_layout.label = layout.label(chann_idx);

% Prepare the neighbours using the filtered layout
cfg = [];
cfg.method = 'triangulation';
cfg.layout = filtered_layout;
cfg.channel = filtered_layout.label; % Ensure channel selection
neighbours_1 = ft_prepare_neighbours(cfg);


cfg        = [];
cfg.method = 'triangulation';
cfg.layout = layout;
neighbours = ft_prepare_neighbours(cfg);


timeaxis = linspace(2.5,4,size(perf{1, 1}.correct.models.extreme_expanded.accuracy  ,2));
freqaxis = linspace(2.5,4,size(perf{1, 1}.correct.models.extreme_expanded.accuracy  ,2));

model_names = fieldnames(perf{1}.correct.models);

correct_pow_models = struct();
incorrect_pow_models = struct();

correct_pow_all_models = struct();
incorrect_pow_all_models = struct();
unattend_pow_all_models = struct();

correct_attend_unattend_pow_all_models = struct();
incorrect_attend_unattend_pow_all_models = struct();

for imodel = 1:numel(model_names)

    model_name = model_names{imodel};

    correct_pow   = {};
    incorrect_pow = {};
    unattend_all  = {};

    correct_pow_all   = [];
    incorrect_pow_all = [];
    unattend_pow_all  = [];

    correct_attend_unattend_pow_all   = [];
    incorrect_attend_unattend_pow_all = [];

    for isubject = 1:numel(settings.subjects)

        C = perf{isubject}.correct.models.(model_name);
        I = perf{isubject}.incorrect.models.(model_name);

        % ------------------------------------------------------------
        % Common z-scoring across all four condition x attention maps
        % ------------------------------------------------------------
        all_vals = [
            C.accuracy
            I.accuracy

            ];

        mean_zscore = mean(all_vals, 'all', 'omitnan');
        std_zscore  = std(all_vals, 0, 'all', 'omitnan');

        % ------------------------------------------------------------
        % Correct attended
        % ------------------------------------------------------------
        correct_pow{1,isubject} = struct;
        correct_pow{1,isubject}.label  = layout.label(1:end-2);
        correct_pow{1,isubject}.dimord = 'chan_time';
        correct_pow{1,isubject}.freq   = freqaxis;
        correct_pow{1,isubject}.time   = timeaxis;

        tmp = (C.accuracy - mean_zscore) ./ std_zscore;

        correct_pow{1,isubject}.powspctrm = tmp;
        correct_pow_all(isubject,:,:) = tmp;


        % ------------------------------------------------------------
        % Incorrect attended
        % ------------------------------------------------------------
        tmp = (I.accuracy - mean_zscore) ./ std_zscore;

        incorrect_pow{1,isubject} = correct_pow{1,isubject};
        incorrect_pow{1,isubject}.powspctrm = tmp;

        incorrect_pow_all(isubject,:,:) = tmp;



    end

    % ------------------------------------------------------------
    % Store by model name
    % ------------------------------------------------------------
    correct_pow_models.(model_name) = correct_pow;
    incorrect_pow_models.(model_name) = incorrect_pow;

    correct_pow_all_models.(model_name) = correct_pow_all;
    incorrect_pow_all_models.(model_name) = incorrect_pow_all;

end


%%


eps_val = 1e-6;

modelA = correct_pow_all_models.extreme_expanded;
modelB = correct_pow_all_models.linear;

modelA(modelA >= 1)  = 1 - eps_val;
modelA(modelA <= -1) = -1 + eps_val;

modelB(modelB >= 1)  = 1 - eps_val;
modelB(modelB <= -1) = -1 + eps_val;

modelA_z = atanh(modelA);
modelB_z = atanh(modelB);

settings.contrast = 'incorrect'; %incorrect unattend baseline
cstat = {};

cstat{1}.label               = layout.label(1:end-2);
cstat{1}.time                = freqaxis;
cstat{1}.individual          = correct_pow_all_models.extreme_vs_middle;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = incorrect_pow_all_models.extreme_vs_middle;

if strcmp(settings.contrast, 'unattend')
    cstat{2}.individual          = unattend_pow_all_models.extreme_expanded;
    cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));
elseif strcmp(settings.contrast, 'incorrect')
    cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));
elseif strcmp(settings.contrast, 'baseline')
    cstat{2}.individual          = zeros(size(correct_pow_all));
    cstat{2}.avg                 = zeros(size(correct_pow_all));
end
%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .1;
cfg.tail                = 1;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_pow_all,1);
% set up design matrix
design = zeros(2,2*nSub);
for i = 1:nSub
    design(1,i) = i;
end
for i = 1:nSub
    design(1,nSub+i) = i;
end
design(2,1:nSub)        = 1;
design(2,nSub+1:2*nSub) = 2;

cfg.design  = design;
cfg.uvar    = 1;
cfg.ivar    = 2;

% run stats
[Fieldtripstats] = ft_timelockstatistics(cfg, cstat{:});
length(find(Fieldtripstats.mask))

Fieldtripstats.posclusters(1).prob

%%

cfg             = [];
cfg.alpha       = .05;
cfg.layout      = layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%%

latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [2.5 4];
cfg.channel         = 'all';
cfg.keepindividual  = 'yes';
cfg.parameter       = 'individual';                          % which parameter to average (note that in fact this contains PLI not power

GA_one         = ft_timelockgrandaverage(cfg,cstat{1});
GA_two          = ft_timelockgrandaverage(cfg,cstat{2});
% T-test
diff_GA             = GA_one;
[h,p,ci,stats]      = ttest(GA_two.individual, GA_one.individual);
diff_GA.powspctrm   = stats.tstat;

% check number of clusters below .05
prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;


    % positive cluster

    statplot                = Fieldtripstats;
    statplot.stat           = statplot.stat  .* msk1;
    statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
    statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
    statplot.dimord         = 'chan';
    cfg                     = [];
    cfg.colormap            = flipud(settings.colour_scheme_1);
    cfg.parameter           = 'stat';
    cfg.layout              = layout;
    % cfg.ylim = [4 20];
    cfg.zlim                = [-max(statplot.stat(:)) max(statplot.stat(:))];
    cfg.gridscale           = 360;
    cfg.style               = 'fill';
    cfg.interpolation       = 'v4';
    cfg.comment             = 'no';
    cfg.marker              = 'on';
    cfg.highlight           = 'on';
    cfg.highlightsymbol     = '*';
    cfg.highlightsize       = 12;
    cfg.highlightchannel    = find(statplot.stat);
    figure; ft_topoplotER(cfg, statplot);

    cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];
end

% plot line plots of clusters

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2)-mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

    figure;
    boundedline(cstat{1}.time,m,s,'k');
    plot(cstat{1}.time,m,'k','linewidth',2);
    hold on

    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));


    sigline   = nan(1,numel(cstat{1, 1}.time));
    %             sigline(stats_time(Fieldtripstats.mask(COI,:)==1)) = 0;
    sigline(TOI) = 0;

    plot(cstat{1, 1}.time,sigline,'r','linewidth',4);


    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('time after second cue onset (s)')
    ylabel('difference similarity')
    set(gca,'TickDir','out')


    if strcmp(settings.contrast, 'baseline')
        title('difference - 2D attend vs baseline')
    elseif strcmp(settings.contrast, 'incorrect')
        title('difference - 2D correct vs incorrect')
    end


    axis tight
    vline(2.5)
    hline(0)

end


%% now use the significant time points to look at the other models
figure;
hold on;

model_list = { ...
    'linear', ...
    'extreme_expanded', ...
    'salience_U', ...
    'extreme_vs_middle', ...
    'centre_expanded', ...
    'centre_vs_edge'};

legend_names = { ...
    'Linear', ...
    'Extreme Expanded', ...
    'Salience U', ...
    'Extreme vs Middle', ...
    'Centre Expanded', ...
    'Centre vs Edge'};

all_lines = nan(length(model_list), length(timeaxis));

for imod = 1:length(model_list)

    model_name = model_list{imod};

    % Correct - incorrect
    d = squeeze( ...
        mean(correct_pow_all_models.(model_name)(:,COI,:),2) - ...
        mean(incorrect_pow_all_models.(model_name)(:,COI,:),2));

    % Mean across subjects
    m = squeeze(nanmean(d,1));

    all_lines(imod,:) = m;

    plot(cstat{1}.time, m, 'LineWidth', 2);

end

% Cosmetics

yline(0, '--k');

xlabel('Time (s)');
ylabel('Correct - Incorrect RSA');

title('Model RSA time courses');

legend(legend_names, ...
    'Location','bestoutside');
colororder(parula(length(model_list)))

set(gca,'FontSize',14);
box off;
axis tight;


%% boxplot

% ------------------------------------------------------------
% Raincloud / boxplot-style figure for model comparison
% Uses mean over COI channels and significant TOI time points
% ------------------------------------------------------------

settings.colour_scheme_1 = brewermap(30,'RdBu');

color1 = settings.colour_scheme_1(7,:);
color2 = settings.colour_scheme_1(23,:);

model_list = { ...
    'linear', ...
    'extreme_expanded', ...
    'salience_U', ...
    'extreme_vs_middle', ...
    'centre_expanded', ...
    'centre_vs_edge'};

legend_names = { ...
    'Linear', ...
    'Extreme expanded', ...
    'Salience U', ...
    'Extreme vs middle', ...
    'Centre expanded', ...
    'Centre vs edge'};

nModels = numel(model_list);
nSub = size(correct_pow_all_models.(model_list{1}),1);

m = nan(nSub,nModels);
pvals = nan(1,nModels);
tvals = nan(1,nModels);

for imod = 1:nModels

    model_name = model_list{imod};

    d = squeeze( ...
        mean(correct_pow_all_models.(model_name)(:,COI,TOI),[2 3],'omitnan') - ...
        mean(incorrect_pow_all_models.(model_name)(:,COI,TOI),[2 3],'omitnan'));

    m(:,imod) = d;

    % ------------------------------------------------------------
    % Test against zero
    % ------------------------------------------------------------
    [~,p,~,stats] = ttest(d);

    pvals(imod) = p;
    tvals(imod) = stats.tstat;

    fprintf('%s: t(%d)=%.3f, p=%.5f\n', ...
        model_name, ...
        numel(d)-1, ...
        stats.tstat, ...
        p);
end

[p_fdr] = mafdr(pvals, 'BHFDR', true);


for imod = 1:nModels
    fprintf('%s: pFDR = %.5f\n', ...
        model_list{imod}, ...
        p_fdr(imod));
end

figure;
hold on;

xpos = 1:nModels;
jitter_width = 0.08;
density_width = 0.35;

for imod = 1:nModels

    y = m(:,imod);
    y = y(~isnan(y));

    x = xpos(imod);

    % Density, mirrored left
    [f, xi] = ksdensity(y);
    f = f ./ max(f) .* density_width;

    fill(x - f, xi, color1, ...
        'FaceAlpha', .30, ...
        'EdgeColor', 'none');

    % Scatter
    scatter(x + jitter_width*randn(size(y)), y, 65, ...
        'MarkerEdgeColor', 'black', ...
        'MarkerFaceColor', color1, ...
        'MarkerFaceAlpha', .35, ...
        'MarkerEdgeAlpha', .45);

    % Mean and SEM
    mu = mean(y,'omitnan');
    sem = std(y,'omitnan') ./ sqrt(numel(y));

    plot([x-.18 x+.18], [mu mu], 'k-', 'LineWidth', 2.5);
    plot([x x], [mu-sem mu+sem], 'k-', 'LineWidth', 2);

end

yline(0,'--k','LineWidth',1.2);

xlim([0.3 nModels+0.7]);
xticks(xpos);
xticklabels(legend_names);
xtickangle(35);

ylabel('Correct - Incorrect RSA');
xlabel('Model RDM');
title('Model comparison in significant time window');

set(gca,'FontSize',13);
box off;
axis square;


%%
% ------------------------------------------------------------
% Pairwise model comparisons
% ------------------------------------------------------------

pairwise_t = nan(nModels, nModels);
pairwise_p = nan(nModels, nModels);

for i = 1:nModels
    for j = 1:nModels

        if i == j
            pairwise_t(i,j) = NaN;
            pairwise_p(i,j) = NaN;
            continue
        end

        diff_ij = m(:,i) - m(:,j);

        [~,p,~,stats] = ttest(diff_ij);

        pairwise_t(i,j) = stats.tstat;
        pairwise_p(i,j) = p;
    end
end

% FDR-correct all unique pairwise comparisons
upper_idx = triu(true(nModels),1);

p_unique = pairwise_p(upper_idx);
p_unique_fdr = mafdr(p_unique, 'BHFDR', true);

pairwise_p_fdr = nan(nModels,nModels);
pairwise_p_fdr(upper_idx) = p_unique_fdr;

% ------------------------------------------------------------
% Plot pairwise t-stat matrix
% Positive = row model > column model
% ------------------------------------------------------------
figure;

imagesc(triu(pairwise_t,1));

axis square;
colorbar;

xticks(1:nModels);
yticks(1:nModels);

xticklabels(legend_names);
yticklabels(legend_names);

xtickangle(45);

title('Pairwise model comparisons (upper triangle)');
set(gca,'FontSize',12);

hold on;

for i = 1:nModels
    for j = 1:nModels

        if ~upper_idx(i,j)
            continue
        end

        p = pairwise_p_fdr(i,j);

        if isnan(p)
            continue
        end

        if p < .001
            txt = '***';
        elseif p < .01
            txt = '**';
        elseif p < .05
            txt = '*';
        else
            txt = '';
        end

        text(j, i, txt, ...
            'HorizontalAlignment','center', ...
            'VerticalAlignment','middle', ...
            'FontSize',14, ...
            'FontWeight','bold', ...
            'Color','k');
    end
end




%% relate sigline to reaction time on a group level
prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2)-mean(cstat{2}.individual(:,COI,:),2));
    %     d = squeeze(mean(cstat{1}.individual(:,COI,:),2));


    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));


    sigline   = nan(1,numel(cstat{1, 1}.time));
    %             sigline(stats_time(Fieldtripstats.mask(COI,:)==1)) = 0;
    sigline(TOI) = 0;

    RT = RT_correct-RT_incorrect;
    %     RT = RT_correct;

    dimensionality_change = mean(d(:,sigline==0),2);

    figure;
    scatter(RT, dimensionality_change, 'filled', 'MarkerFaceColor', '#0072BD');
    xlabel('RT', 'FontSize', 12);
    ylabel('Similarity difference', 'FontSize', 12);
    title('Correlation', 'FontSize', 14);
    grid on;
    box on;
    hold on;

    % Fit a linear regression line
    p = polyfit(RT, dimensionality_change, 1);
    f = polyval(p, RT);
    plot(RT, f, 'r-', 'LineWidth', 1.5);


    % Add legend
    legend('Data', 'Linear Fit', 'Location', 'best');

    % Customize the plot appearance
    set(gca, 'FontSize', 10);  % Set font size for axis labels
    set(gcf, 'Color', 'w');    % Set background color of the figure to white


    % Can see that subject 6 is off the radar a bit.

    yfit = polyval(p, RT);
    yresid = dimensionality_change - yfit;
    SSresid = sum(yresid.^2);
    SStotal = (length(dimensionality_change)-1) * var(dimensionality_change);
    rsq = 1 - SSresid/SStotal;
    disp(['R-squared: ', num2str(rsq)]);

    % Since we don't see R-Squares that are close to 1, there is probably not a
    % linear relationship, so I will go for a non-linear method such as
    % Spearman.

    [rho_rt_dim, p_rt_dim] = corr(RT',dimensionality_change, 'type', 'Spearman');

    rho(icluster,:) = rho_rt_dim;
    p_value(icluster,:) = p_rt_dim
end

%% correlate RT across time

data_to_correlate   = d;
RT = RT_correct;
settings.prc_overlap = .7;
fs              = 1/(correct_pow{1, 1}.freq(2)-correct_pow{1, 1}.freq(1));
chunk_size      = round(100/((1/fs)*1000)); % Size of each chunk
overlap_size    = round(chunk_size * settings.prc_overlap);
num_chunks      = floor((size(cstat{1, 1}.individual,3) - overlap_size) / (chunk_size - overlap_size));
TOI_corr        = linspace(correct_pow{1, 1}.freq(1), correct_pow{1, 1}.freq(end),num_chunks);

rho_across_time = [];
p_across_time   = [];
for itime = 1:num_chunks
    start_idx   = (itime - 1) * (chunk_size - overlap_size) + 1;
    end_idx     = start_idx + chunk_size - 1;


    [rho_tmp, p_tmp]        = corr(mean(data_to_correlate(:,start_idx:end_idx),2), RT','type', 'spearman');
    rho_across_time(itime)  = rho_tmp;
    p_across_time(itime)    = p_tmp;
end

rho_across_time_perm = [];
p_across_time_perm   = [];
for nu_perm = 1:500
    rand_rt = randperm(numel(perf));

    for itime = 1:num_chunks
        start_idx   = (itime - 1) * (chunk_size - overlap_size) + 1;
        end_idx     = start_idx + chunk_size - 1;

        [rho_tmp, p_tmp]                    = corr(mean(data_to_correlate(rand_rt,start_idx:end_idx),2), RT','type', 'spearman');
        rho_across_time_perm(nu_perm,itime) = rho_tmp;
        p_across_time_perm(nu_perm,itime)   = p_tmp;
    end
end

xlimits_ind             = nearest(TOI_corr, 2.5):nearest(TOI_corr, 4);


alpha = 0.05;
z_threshold = norminv(1 - alpha/2);

zvalue_rho = (rho_across_time(xlimits_ind)-(mean(rho_across_time_perm(:,xlimits_ind))))./std(rho_across_time_perm(:,xlimits_ind));

xlimits = TOI_corr(xlimits_ind);
plot(xlimits, zvalue_rho,'linewidth', 3)

hold on
plot(xlimits, z_threshold * ones(size(xlimits)), 'r--');  % positive threshold
plot(xlimits, -z_threshold * ones(size(xlimits)), 'r--'); % negative threshold
below_threshold = zvalue_rho < -z_threshold;

scatter(xlimits(below_threshold), zvalue_rho(below_threshold), 'r', 'filled', 'MarkerFaceAlpha', 0.5)

ylim([-3 3])
xlim([2.5 4])
set(gca,'FontSize',16)
set(gca,'TickDir','out')

hold off

xlabel('Ripple time (sec)')
ylabel('Z-transformed correlation')
title('Z-value of correlation Across Time')

legend('Z-value', 'Positive Threshold', 'Negative Threshold', 'Location', 'NorthEast')

