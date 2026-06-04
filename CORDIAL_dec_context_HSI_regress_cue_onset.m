clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
settings.path_functions     = '//Users/kerrenadmin/Desktop/Other_projects/Dimensionality_ripples_Casper_and_Bernhard/';
% subject 9, 14, bad data, 18 difference data and trialinfo (April 2024)
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};


settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'ERP_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.path_functions,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.path_functions,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))

settings.colour_scheme_1 = brewermap(30,'RdBu');

settings.colour_map = brewermap(30,'RdBu');
%% settings

settings.bs_correct             = 1; % 0 = none | 1 = % baseline change | 2 = zscore across time
settings.bs_period              = [-.2 0]; % for option 1 above

settings.TOI                    = [-1.5 5]; % time in trial
settings.TOI_to_decode          = [-.2 4];

settings.do_smoothdata          = 1; % use matlabs smoothdata function for running average
settings.smooth_win             = .4; % .100, [] running average time window in seconds;

settings.fsample = 250;



% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

settings.z_score            = 0; % zscore original data
settings.noise_normalise    = 1;
settings.cocktail           = 1;

settings.lp_filter              = 'no'; % for TFR
settings.lp_freq                = 30; % for TFR


% decoding
settings.classifier             = 'lda';
settings.metric                 = 'auc';
settings.zscore_data4class      = 0;
settings.TOI_samples            = settings.TOI_to_decode(1):1/settings.fsample:settings.TOI_to_decode(2);
settings.timesteps              = round(linspace(1,numel(settings.TOI_samples), round(numel(settings.TOI_samples)/2))) ; % in s

% if Vax pwr spectra analysis (set baseline to 0)
settings.pwrspectra = 0;
if settings.pwrspectra == 1
    settings.bs_correct             = 0; % 0 = none | 1 = % baseline change | 2 = zscore across time
    settings.FOI       = [3:1:30,40:5:100];
    settings.cycles                         = ceil(settings.FOI * 0.5); % ~ 500 ms for each frequency
    settings.cycles(settings.cycles < 5)    = 5;
    settings.theta     = 3:7;
    settings.alphabeta = 8:30;
    settings.gamma     = 40:100;
end


perf    = cell(1,numel(settings.subjects));

numWorkers = 5; %

parpool('local', numWorkers);

parfor isubject = 1:numel(settings.subjects)

    isubject

    tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data = tmp.data_tmp;
    trialinfo   = data.trialinfo;

    trlinfo = cell2mat(data.trialinfo);

    if settings.pick_channels == 1

        cfg                 = [];
        cfg.lpfilter        = settings.lp_filter;
        cfg.lpfreq          = settings.lp_freq;
        cfg.channel         = {'MEGGRAD'};
        data                = ft_preprocessing(cfg, data);

        if settings.combine_planar == 1
            cfg         = [];
            cfg.method  = 'sum';
            data        = ft_combineplanar(cfg,data);
        end

        cfg             = [];
        cfg.keeptrials  = 'yes';
        cfg.latency     = [settings.TOI(1) settings.TOI(2)];
        cfg.removemean  = 'no';

        data    = ft_timelockanalysis(cfg, data);

    elseif settings.pick_channels == 2

        cfg                 = [];
        cfg.channel         = {'MEGMAG'};
        data                = ft_preprocessing(cfg, data);

        cfg             = [];
        cfg.keeptrials  = 'yes';
        cfg.latency     = [settings.TOI(1) settings.TOI(2)];
        cfg.removemean  = 'no';
        data            = ft_timelockanalysis(cfg, data);

    end

    fsample         = round(1/(data.time(2)-data.time(1)));



    %% cocktail blank removal
    % This step removes the average across trials for each channel and time point, effectively centering the data within the trial dimension.
    % The resulting data_tmp.trial will have a mean of 0 across trials for every channel and time point.

    if settings.cocktail == 1

        mean_pattern = mean(data.trial, 1);

        data.trial = bsxfun(@minus, data.trial, mean_pattern);

    end

    if settings.noise_normalise == 1

        [nTrials, nChannels, nTimePoints] = size(data.trial);
        reshaped_data = reshape(permute(data.trial, [2, 1, 3]), nChannels, []);

        P_shrink = cov1Para(reshaped_data');

        [V, D] = eig(P_shrink);
        P_inv_sqrt = V * diag(1./sqrt(diag(D))) * V';

        for iTrial = 1:nTrials

            data.trial(iTrial, :, :) = P_inv_sqrt * squeeze(data.trial(iTrial, :, :)); % Removes channel correlations and normalizes the channel variances (basically whitening the data).

        end

    end

    %% Optional running mean filter

    if ~isempty(settings.smooth_win)
        data.trial = smoothdata(data.trial,3,'movmean',settings.smooth_win*fsample);
    end

    %% Optional baseline correction

    if settings.bs_correct == 1

        % training data
        bl_idx                  = nearest(data.time,settings.bs_period(1)):nearest(data.time,settings.bs_period(2));
        bldat                   = mean(data.trial(:,:,bl_idx),3);
        blmat                   = repmat(bldat,[1 1 size(data.trial,3)]);
        data.trial              = data.trial - blmat;

    end

    %% If I want to do Vaz 2019 power spectra

    if settings.pwrspectra == 1

        fsample = 1/(data.time(2)-data.time(1));

        tfr_cfg             = [];
        tfr_cfg.output      = 'pow';
        tfr_cfg.method      = 'wavelet';
        tfr_cfg.taper       = 'hanning';
        tfr_cfg.foi         = settings.FOI;
        tfr_cfg.pad         = 'nextpow2';
        tfr_cfg.width       = settings.cycles;
        tfr_cfg.keeptrials  = 'yes';
        tfr_cfg.polyremoval = 1;
        tfr_cfg.toi         = [-.5:(1/fsample)*2:4];
        data_tmp            = ft_freqanalysis(tfr_cfg,data);

        cfg                 = [];
        cfg.baseline        = [-.5 -.1];
        cfg.baselinetype    = 'db';
        data_tmp                = ft_freqbaseline(cfg,data_tmp);

        % after ft_freqanalysis
        log_power = log(data_tmp.powspctrm);   % trials x chan x freq x time

        % z-score continuous-time log power for each trial/channel/frequency
        z_power = zscore(log_power, [], 4);

        bin_width = 0.5;
        bin_step  = 0.025;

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

        data.trial = squeeze(mean(band_power,3));
        data.time = bin_ends;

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

    data.trialinfo = trialinfo;

    %% take three different contexts

    reward_structure = [trlinfo.reward_structure];
    reward_structure = strsplit(reward_structure);
    reward_structure(1) = [];

    unique_context = unique([reward_structure]);
    [~, order] = sort(cellfun(@numel, unique_context));
    unique_context = unique_context(order);

    tmp_hsi = load('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/computational_modelling/perf_HSI_action_all')

    nu_trial = [trlinfo.number_trial];
    nu_trials_HSI = 1:length(tmp_hsi.perf_HSI{isubject}.pred_error);

    valid_trials    = ismember(nu_trials_HSI, nu_trial);
    pe_all          = tmp_hsi.perf_HSI{isubject}.pred_error(valid_trials); % PE per trial
    unsigned_pe_all = abs(tmp_hsi.perf_HSI{isubject}.pred_error(valid_trials)); % unsigned PE per trial
    beliefs         = tmp_hsi.perf_HSI{isubject}.beliefs(valid_trials)'; % beliefs per trial
    Q_values        = tmp_hsi.perf_HSI{isubject}.Q_values(valid_trials,:); % Q_values per trial
    entropy         = tmp_hsi.perf_HSI{isubject}.entropy(valid_trials); % entropy per trial

    tmp_context = [];
    for itrial = 1:size(reward_structure,2)
        if strcmp(reward_structure(itrial),unique_context(:,1))
            tmp_context(itrial) = 1;
        elseif strcmp(reward_structure(itrial),unique_context(:,2))
            tmp_context(itrial) = 2;
        elseif strcmp(reward_structure(itrial),unique_context(:,3))
            tmp_context(itrial) = 3;
        end
    end

    % context 1
    idx_1 = tmp_context == 1;
    idx_2 = tmp_context == 2;
    idx_3 = tmp_context == 3;


    data_train = data.trial;

    data_to_classify    = cat(1,data_train);
    which_stim          = cat(1,tmp_context);
    trlinfo             = cat(1,trlinfo);

    test_data_tmp = [];


    % Define unique classes
    unique_classes = unique(which_stim);

    % Initialize confusion matrix
    num_classes = length(unique_classes);
    confusion_matrix = zeros(num_classes, num_classes);
    dec_diag = [];
    dec_TGM = [];


    % ------------------------------------------------------------
    % Decode context 1/2/3 from MEG data
    % data.trial = trials x channels x time
    % tmp_context = 1 x trials or trials x 1, values 1/2/3
    % ------------------------------------------------------------

    labels = tmp_context(:);
    data_to_classify = data.trial;   % trials x channels x time

    TOI = nearest(data.time,-.2):4:nearest(data.time,4);

    time_vec = data.time(TOI);

    kfolds  = 3;
    nrep    = 5;

    run_ids_use = ones(size(labels));

    % Trialwise variables before filtering
    pe_tminus1      = [nan; pe_all(1:end-1)];
    belief_tminus1  = [nan; beliefs(1:end-1)];
    entropy_tminus1 = [nan; entropy(1:end-1)];

    correct_idx   = [trlinfo.accuracy]' == 1;
    incorrect_idx = [trlinfo.accuracy]' == 0;

    % Remove bad / missing labels
    valid_trials = ~isnan(labels) & labels > 0;

    labels              = labels(valid_trials);
    data_to_classify    = data_to_classify(valid_trials,:,:);
    run_ids_use         = run_ids_use(valid_trials);

    beliefs         = beliefs(valid_trials);
    entropy         = entropy(valid_trials);
    pe_all          = pe_all(valid_trials);
    unsigned_pe_all = unsigned_pe_all(valid_trials);

    pe_tminus1      = pe_tminus1(valid_trials);
    belief_tminus1  = belief_tminus1(valid_trials);
    entropy_tminus1 = entropy_tminus1(valid_trials);

    correct_idx     = correct_idx(valid_trials);
    incorrect_idx   = incorrect_idx(valid_trials);

    n_trials    = numel(labels);
    n_time      = length(TOI);
    n_chan      = size(data_to_classify,2);
    classes_all = unique(labels);
    n_classes   = numel(classes_all);

    % -------------------------------------------------------------------------
    % All-channel outputs: same as before
    % -------------------------------------------------------------------------
    dec_acc_rep = nan(n_time, nrep);
    true_context_score_time_rep = nan(n_trials, n_time, nrep);
    score_all_time_rep = nan(n_trials, n_classes, n_time, nrep);

    betas_belief_rep = nan(n_time, nrep);
    betas_entropy_rep = nan(n_time, nrep);
    betas_pe_all_rep = nan(n_time, nrep);
    unsigned_betas_pe_all_rep = nan(n_time, nrep);
    betas_joint_rep = nan(n_time, 3, nrep);
    betas_joint_lagPE_rep = nan(n_time, 3, nrep);

    betas_joint_correct_rep   = nan(n_time, 3, nrep);
    betas_joint_incorrect_rep = nan(n_time, 3, nrep);
    betas_joint_lagPE_correct_rep   = nan(n_time, 3, nrep);
    betas_joint_lagPE_incorrect_rep = nan(n_time, 3, nrep);

    tic
    for irep = 1:nrep

        irep

        % =====================================================================
        % DECODING
        % =====================================================================
        for it = 1:n_time

            it
            tidx = TOI(it);

            % Make X trials x channels x time, with singleton time
            X = data_to_classify(:,:,tidx);
            X = reshape(X, size(X,1), size(X,2), 1);

            % -----------------------------------------------------------------
            % All channels together
            % -----------------------------------------------------------------
            [acc_all, score_all, true_score_all, yhat_all, valid_idx_all] = ...
                decode_context_multiclass(X, labels, run_ids_use, kfolds, 'allchannels');

            dec_acc_rep(it,irep) = acc_all;
            true_context_score_time_rep(:,it,irep) = true_score_all;
            score_all_time_rep(:,:,it,irep) = score_all;

          
        end

        % =====================================================================
        % ALL-CHANNEL REGRESSIONS: original analyses
        % =====================================================================
        for it = 1:n_time

            y = true_context_score_time_rep(:,it,irep);

            valid = ~isnan(y) & ~isnan(beliefs);
            if sum(valid) > 10
                mdl = fitlm(beliefs(valid), y(valid));
                betas_belief_rep(it,irep) = mdl.Coefficients.Estimate(2);
            end

            valid = ~isnan(y) & ~isnan(entropy);
            if sum(valid) > 10
                mdl = fitlm(entropy(valid), y(valid));
                betas_entropy_rep(it,irep) = mdl.Coefficients.Estimate(2);
            end

            valid = ~isnan(y) & ~isnan(unsigned_pe_all);
            if sum(valid) > 10
                mdl = fitlm(unsigned_pe_all(valid), y(valid));
                betas_pe_all_rep(it,irep) = mdl.Coefficients.Estimate(2);

                mdl = fitlm(unsigned_pe_all(valid), y(valid));
                unsigned_betas_pe_all_rep(it,irep) = mdl.Coefficients.Estimate(2);
            end

            Xjoint = [beliefs entropy unsigned_pe_all];
            valid = ~isnan(y) & all(~isnan(Xjoint),2);

            if sum(valid) > 10
                mdl = fitlm(Xjoint(valid,:), y(valid));
                betas_joint_rep(it,:,irep) = mdl.Coefficients.Estimate(2:4);
            end

            valid_correct = correct_idx & ~isnan(y) & all(~isnan(Xjoint),2);
            valid_incorrect = incorrect_idx & ~isnan(y) & all(~isnan(Xjoint),2);

            if sum(valid_correct) > 10
                mdl_c = fitlm(Xjoint(valid_correct,:), y(valid_correct));
                betas_joint_correct_rep(it,:,irep) = mdl_c.Coefficients.Estimate(2:4);
            end

            if sum(valid_incorrect) > 10
                mdl_i = fitlm(Xjoint(valid_incorrect,:), y(valid_incorrect));
                betas_joint_incorrect_rep(it,:,irep) = mdl_i.Coefficients.Estimate(2:4);
            end

            Xlag = [beliefs entropy pe_tminus1];
            valid = ~isnan(y) & all(~isnan(Xlag),2);

            if sum(valid) > 10
                mdl = fitlm(Xlag(valid,:), y(valid));
                betas_joint_lagPE_rep(it,:,irep) = mdl.Coefficients.Estimate(2:4);
            end

            Xlag_currentbelief = [beliefs entropy pe_tminus1];

            valid_correct_lag = correct_idx & ~isnan(y) & all(~isnan(Xlag_currentbelief),2);
            valid_incorrect_lag = incorrect_idx & ~isnan(y) & all(~isnan(Xlag_currentbelief),2);

            if sum(valid_correct_lag) > 10
                mdl_c_lag = fitlm(Xlag_currentbelief(valid_correct_lag,:), y(valid_correct_lag));
                betas_joint_lagPE_correct_rep(it,:,irep) = mdl_c_lag.Coefficients.Estimate(2:4);
            end

            if sum(valid_incorrect_lag) > 10
                mdl_i_lag = fitlm(Xlag_currentbelief(valid_incorrect_lag,:), y(valid_incorrect_lag));
                betas_joint_lagPE_incorrect_rep(it,:,irep) = mdl_i_lag.Coefficients.Estimate(2:4);
            end
        end

    end

    % -------------------------------------------------------------------------
    % Average across repetitions: all-channel
    % -------------------------------------------------------------------------
    dec_acc = mean(dec_acc_rep, 2, 'omitnan');
    true_context_score_time = mean(true_context_score_time_rep, 3, 'omitnan');
    score_all_time = mean(score_all_time_rep, 4, 'omitnan');

    betas_belief = mean(betas_belief_rep, 2, 'omitnan');
    betas_entropy = mean(betas_entropy_rep, 2, 'omitnan');
    betas_pe_all = mean(betas_pe_all_rep, 2, 'omitnan');
    unsigned_betas_pe_all = mean(unsigned_betas_pe_all_rep, 2, 'omitnan');

    betas_joint = mean(betas_joint_rep, 3, 'omitnan');
    betas_joint_lagPE = mean(betas_joint_lagPE_rep, 3, 'omitnan');

    betas_joint_correct = mean(betas_joint_correct_rep, 3, 'omitnan');
    betas_joint_incorrect = mean(betas_joint_incorrect_rep, 3, 'omitnan');

    betas_joint_lagPE_correct = mean(betas_joint_lagPE_correct_rep, 3, 'omitnan');
    betas_joint_lagPE_incorrect = mean(betas_joint_lagPE_incorrect_rep, 3, 'omitnan');

    % -------------------------------------------------------------------------
    % Store results: all-channel, original names
    % -------------------------------------------------------------------------
    perf{isubject}.pe_tminus1 = pe_tminus1;
    perf{isubject}.belief_tminus1 = belief_tminus1;
    perf{isubject}.entropy_tminus1 = entropy_tminus1;

    perf{isubject}.beliefs = beliefs;
    perf{isubject}.entropy = entropy;
    perf{isubject}.pe_all = pe_all;
    perf{isubject}.unsigned_pe_all = unsigned_pe_all;

    perf{isubject}.true_context_score_time = true_context_score_time;
    perf{isubject}.dec_acc = dec_acc;
    perf{isubject}.betas_belief = betas_belief;
    perf{isubject}.betas_entropy = betas_entropy;
    perf{isubject}.betas_pe_all = betas_pe_all;
    perf{isubject}.unsigned_betas_pe_all = unsigned_betas_pe_all;
    perf{isubject}.betas_joint = betas_joint;
    perf{isubject}.score_all = score_all_time;
    perf{isubject}.betas_joint_lagPE = betas_joint_lagPE;
    perf{isubject}.betas_joint_correct = betas_joint_correct;
    perf{isubject}.betas_joint_incorrect = betas_joint_incorrect;
    perf{isubject}.betas_joint_lagPE_correct = betas_joint_lagPE_correct;
    perf{isubject}.betas_joint_lagPE_incorrect = betas_joint_lagPE_incorrect;

    perf{isubject}.trl_info = trlinfo;
    perf{isubject}.time = time_vec;
    perf{isubject}.labels = labels;

    toc
end


delete(gcp);

return

%% plot


%% ============================================================
% Group-level collection and plotting for context decoding / HSI regressions
% Assumes perf{isubject} contains:
%   true_context_score_time : trials x time
%   dec_acc                 : time x 1
%   betas_belief            : time x 1
%   betas_entropy           : time x 1
%   betas_pe_all            : time x 1
%   betas_joint             : time x 3
%   beliefs                 : trials x 1
%   entropy                 : trials x 1
%   pe_all                  : trials x 1
%   labels                  : trials x 1
%   trl_info                : trials x 1 struct
%   time                    : 1 x time
%% ============================================================

nSub = numel(settings.subjects);

% Get time vector
time = perf{1}.time(:)';
nTime = numel(time);

% Preallocate subject-level arrays
dec_acc_all              = nan(nSub, nTime);

beta_belief_all          = nan(nSub, nTime);
beta_entropy_all         = nan(nSub, nTime);
beta_pe_all              = nan(nSub, nTime);

beta_pe_all_tminus1      = nan(nSub, nTime);

beta_joint_belief_all    = nan(nSub, nTime);
beta_joint_entropy_all   = nan(nSub, nTime);
beta_joint_pe_all        = nan(nSub, nTime);

beta_joint_correct_belief_all   = nan(nSub, nTime);
beta_joint_correct_entropy_all  = nan(nSub, nTime);
beta_joint_correct_pe_all       = nan(nSub, nTime);
beta_joint_incorrect_belief_all = nan(nSub, nTime);
beta_joint_incorrect_entropy_all= nan(nSub, nTime);
beta_joint_incorrect_pe_all     = nan(nSub, nTime);

beta_joint_lag_correct_belief_all   = nan(nSub, nTime);
beta_joint_lag_correct_entropy_all  = nan(nSub, nTime);
beta_joint_lag_correct_pe_all       = nan(nSub, nTime);
beta_joint_lag_incorrect_belief_all = nan(nSub, nTime);
beta_joint_lag_incorrect_entropy_all= nan(nSub, nTime);
beta_joint_lag_incorrect_pe_all     = nan(nSub, nTime);

beta_joint_unsigned_pe_all = nan(nSub, nTime);

beta_joint_lagPE_belief_all    = nan(nSub, nTime);
beta_joint_lagPE_entropy_all   = nan(nSub, nTime);
beta_joint_lagPE_pe_all        = nan(nSub, nTime);

evidence_all             = nan(nSub, nTime);
evidence_correct_all     = nan(nSub, nTime);
evidence_incorrect_all   = nan(nSub, nTime);

evidence_high_belief_all = nan(nSub, nTime);
evidence_low_belief_all  = nan(nSub, nTime);

evidence_high_ent_all    = nan(nSub, nTime);
evidence_low_ent_all     = nan(nSub, nTime);

evidence_pos_pe_all      = nan(nSub, nTime);
evidence_neg_pe_all      = nan(nSub, nTime);

evidence_pos_unsigned_pe_all      = nan(nSub, nTime);
evidence_neg_unsigned_pe_all      = nan(nSub, nTime);

evidence_infer_recovered_all = nan(nSub, nTime);
evidence_infer_failed_all    = nan(nSub, nTime);

belief_infer_recovered_all   = nan(nSub,1);
belief_infer_failed_all      = nan(nSub,1);

entropy_infer_recovered_all  = nan(nSub,1);
entropy_infer_failed_all     = nan(nSub,1);

n_infer_recovered            = nan(nSub,1);
n_infer_failed               = nan(nSub,1);

mean_belief_all          = nan(nSub,1);
mean_entropy_all         = nan(nSub,1);
mean_pe_all              = nan(nSub,1);

evidence_by_pos_all = nan(nSub,8);
belief_by_pos_all   = nan(nSub,8);
entropy_by_pos_all  = nan(nSub,8);
pe_by_pos_all       = nan(nSub,8);

evidence_correct_by_pos_all   = nan(nSub,8);
evidence_incorrect_by_pos_all = nan(nSub,8);

evidence_t1_recovered_all = nan(nSub, nTime);
evidence_t1_failed_all    = nan(nSub, nTime);

belief_t1_recovered_all   = nan(nSub,1);
belief_t1_failed_all      = nan(nSub,1);

entropy_t1_recovered_all  = nan(nSub,1);
entropy_t1_failed_all     = nan(nSub,1);

for isubject = 1:nSub

    fprintf('Collecting subject %d/%d\n', isubject, nSub);

    P = perf{isubject};

    trlinfo  = P.trl_info;

    %     labels = P.labels(:);
    score_all = P.score_all;  % trials x classes x time

    evidence = P.true_context_score_time;   % trials x time
    evidence = zscore(evidence, 0, 1);

    beliefs  = P.beliefs(:);
    entropy  = P.entropy(:);
    pe       = P.unsigned_pe_all(:); % signed or unsigned

    % Behavioural correctness
    correct_idx   = [trlinfo.accuracy]' == 1;
    incorrect_idx = [trlinfo.accuracy]' == 0;

    % Safety check
    nTrials = size(evidence,1);
    if numel(correct_idx) ~= nTrials
        error('Subject %d: trlinfo and evidence trial counts do not match.', isubject);
    end

    % ------------------------------------------------------------
    % Store decoding accuracy and regression betas
    % ------------------------------------------------------------
    dec_acc_all(isubject,:) = P.dec_acc(:)';

    beta_belief_all(isubject,:)  = P.unsigned_betas_pe_all(:)';
    beta_entropy_all(isubject,:) = P.betas_entropy(:)';
    beta_pe_all(isubject,:)      = P.betas_pe_all(:)';

    beta_pe_all_tminus1         = P.pe_tminus1(:)';

    beta_joint_belief_all(isubject,:)  = P.betas_joint(:,1)';
    beta_joint_entropy_all(isubject,:) = P.betas_joint(:,2)';
    beta_joint_pe_all(isubject,:)      = P.betas_joint(:,3)';

    beta_joint_correct_belief_all(isubject,:)  = P.betas_joint_correct(:,1)';
    beta_joint_correct_entropy_all(isubject,:) = P.betas_joint_correct(:,2)';
    beta_joint_correct_pe_all(isubject,:)      = P.betas_joint_correct(:,3)';

    beta_joint_incorrect_belief_all(isubject,:)  = P.betas_joint_incorrect(:,1)';
    beta_joint_incorrect_entropy_all(isubject,:) = P.betas_joint_incorrect(:,2)';
    beta_joint_incorrect_pe_all(isubject,:)      = P.betas_joint_incorrect(:,3)';

    beta_joint_lag_correct_belief_all(isubject,:)   = P.betas_joint_lagPE_correct(:,1)';
    beta_joint_lag_correct_entropy_all(isubject,:)  = P.betas_joint_lagPE_correct(:,2)';
    beta_joint_lag_correct_pe_all(isubject,:)       = P.betas_joint_lagPE_correct(:,3)';
    beta_joint_lag_incorrect_belief_all(isubject,:) = P.betas_joint_lagPE_incorrect(:,1)';
    beta_joint_lag_incorrect_entropy_all(isubject,:)= P.betas_joint_lagPE_incorrect(:,2)';
    beta_joint_lag_incorrect_pe_all(isubject,:)     = P.betas_joint_lagPE_incorrect(:,3)';

    beta_joint_unsigned_pe_all(isubject,:)      = P.unsigned_betas_pe_all(:)';

    beta_joint_lagPE_belief_all(isubject,:)  = P.betas_joint_lagPE(:,1)';
    beta_joint_lagPE_entropy_all(isubject,:) = P.betas_joint_lagPE(:,2)';
    beta_joint_lagPE_pe_all(isubject,:)      = P.betas_joint_lagPE(:,3)';

    % ------------------------------------------------------------
    % Overall true-context neural evidence
    % ------------------------------------------------------------
    evidence_all(isubject,:) = mean(evidence, 1, 'omitnan');

    % ------------------------------------------------------------
    % Correct vs incorrect trials
    % ------------------------------------------------------------
    evidence_correct_all(isubject,:) = mean(evidence(correct_idx,:), 1, 'omitnan');

    if any(incorrect_idx)
        evidence_incorrect_all(isubject,:) = mean(evidence(incorrect_idx,:), 1, 'omitnan');
    end

    % ------------------------------------------------------------
    % High vs low belief split within subject
    % ------------------------------------------------------------
    belief_med = median(beliefs, 'omitnan');

    high_belief_idx = beliefs >= belief_med;
    low_belief_idx  = beliefs <  belief_med;

    evidence_high_belief_all(isubject,:) = mean(evidence(high_belief_idx,:), 1, 'omitnan');
    evidence_low_belief_all(isubject,:)  = mean(evidence(low_belief_idx,:), 1, 'omitnan');

    % ------------------------------------------------------------
    % High vs low entropy split within subject
    % ------------------------------------------------------------
    entropy_med = median(entropy, 'omitnan');

    high_ent_idx = entropy >= entropy_med;
    low_ent_idx  = entropy <  entropy_med;

    evidence_high_ent_all(isubject,:) = mean(evidence(high_ent_idx,:), 1, 'omitnan');
    evidence_low_ent_all(isubject,:)  = mean(evidence(low_ent_idx,:), 1, 'omitnan');

    % ------------------------------------------------------------
    % Positive vs negative PE split
    % ------------------------------------------------------------

    % unsigned PE
    pe_med = median(pe,'omitnan');
    high_abs_pe_idx = pe >= pe_med;
    low_abs_pe_idx  = pe <  pe_med;

    evidence_pos_pe_all(isubject,:) = mean(evidence(high_abs_pe_idx,:),1,'omitnan');
    evidence_neg_pe_all(isubject,:)  = mean(evidence(low_abs_pe_idx,:),1,'omitnan');

    % ------------------------------------------------------------
    % Abolute PE scross time
    % ------------------------------------------------------------

    % unsigned PE
    pe_med = median(pe,'omitnan');
    high_abs_pe_idx = pe >= pe_med;
    low_abs_pe_idx  = pe <  pe_med;

    evidence_pos_unsigned_pe_all(isubject,:) = mean(evidence(high_abs_pe_idx,:),1,'omitnan');
    evidence_neg_unsigned_pe_all(isubject,:)  = mean(evidence(low_abs_pe_idx,:),1,'omitnan');


    % Store subject summaries
    mean_belief_all(isubject)  = mean(beliefs, 'omitnan');
    mean_entropy_all(isubject) = mean(entropy, 'omitnan');
    mean_pe_all(isubject)      = mean(pe, 'omitnan');

    toi_avg = time >= 1.8 & time <= 3.7;

    trial_pos = [trlinfo.trial_nu_within_char]';

    evidence_100_500 = mean(evidence(:,toi_avg), 2, 'omitnan');

    for ipos = 1:8
        pos_idx = trial_pos == ipos;

        evidence_by_pos_all(isubject, ipos) = mean(evidence_100_500(pos_idx), 'omitnan');
        belief_by_pos_all(isubject, ipos)   = mean(beliefs(pos_idx), 'omitnan');
        entropy_by_pos_all(isubject, ipos)  = mean(entropy(pos_idx), 'omitnan');
        pe_by_pos_all(isubject, ipos)       = mean(pe(pos_idx), 'omitnan');

        evidence_correct_by_pos_all(isubject, ipos) = ...
            mean(evidence_100_500(pos_idx & correct_idx), 'omitnan');

        evidence_incorrect_by_pos_all(isubject, ipos) = ...
            mean(evidence_100_500(pos_idx & incorrect_idx), 'omitnan');
    end

    % ------------------------------------------------------------
    % Inference recovery analysis
    % First trial after context switch was incorrect.
    % Then compare trial 2 when participants recovered vs stayed incorrect.
    % ------------------------------------------------------------


    % First trials in new context
    t1_idx = find(trial_pos == 1);

    % Only keep cases where the next trial exists and is trial position 2
    valid_t1 = t1_idx < nTrials & trial_pos(t1_idx + 1) == 2;
    t1_idx = t1_idx(valid_t1);

    % Corresponding second trials
    t2_idx = t1_idx + 1;

    % We focus on cases where trial 1 was incorrect
    t1_initial_error = incorrect_idx(t1_idx);

    t1_idx = t1_idx(t1_initial_error);
    t2_idx = t2_idx(t1_initial_error);

    % Recovery: incorrect on trial 1, correct on trial 2
    recovered_t1_idx = t1_idx(correct_idx(t2_idx));
    recovered_t2_idx = t2_idx(correct_idx(t2_idx));

    % Failed inference: incorrect on trial 1, incorrect again on trial 2
    failed_t1_idx = t1_idx(incorrect_idx(t2_idx));
    failed_t2_idx = t2_idx(incorrect_idx(t2_idx));

    % Store counts
    n_infer_recovered(isubject) = numel(recovered_t2_idx);
    n_infer_failed(isubject)    = numel(failed_t2_idx);

    % ------------------------------------------------------------
    % Neural evidence on second trial: recovered vs failed
    % ------------------------------------------------------------

    if ~isempty(recovered_t2_idx)
        evidence_infer_recovered_all(isubject,:) = ...
            mean(evidence(recovered_t2_idx,:), 1, 'omitnan');

        belief_infer_recovered_all(isubject) = ...
            mean(beliefs(recovered_t2_idx), 'omitnan');

        entropy_infer_recovered_all(isubject) = ...
            mean(entropy(recovered_t2_idx), 'omitnan');
    end

    if ~isempty(failed_t2_idx)
        evidence_infer_failed_all(isubject,:) = ...
            mean(evidence(failed_t2_idx,:), 1, 'omitnan');

        belief_infer_failed_all(isubject) = ...
            mean(beliefs(failed_t2_idx), 'omitnan');

        entropy_infer_failed_all(isubject) = ...
            mean(entropy(failed_t2_idx), 'omitnan');
    end

end

%% ============================================================
% Plotting helper
%% ============================================================

plot_mean_sem = @(x, Y, lineSpec, labelText) ...
    local_plot_mean_sem(x, Y, lineSpec, labelText);

%% ------------------------------------------------------------
% 1. Decoding accuracy
%% ------------------------------------------------------------

figure('units','normalized','outerposition',[0 0 1 1]);
subplot(3,3,1)
hold on;
plot_mean_sem(time, dec_acc_all, 'k', 'Context decoding');
yline(1/3, '--', 'Chance');
xline(0, ':');
xlabel('Time (s)');
ylabel('Balanced accuracy');
title('Context decoding accuracy');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 2. True-context decoder evidence: correct vs incorrect
%% ------------------------------------------------------------


subplot(3,3,2)
hold on;
plot_mean_sem(time, evidence_correct_all, 'k', 'Correct');
plot_mean_sem(time, evidence_incorrect_all, 'r', 'Incorrect');
xline(0, ':');
xlabel('Time (s)');
ylabel('Decoder evidence for true context');
title('True-context neural evidence: correct vs incorrect trials');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 3. True-context decoder evidence: high vs low belief
%% ------------------------------------------------------------


subplot(3,3,3)
hold on;
plot_mean_sem(time, evidence_high_belief_all, 'k', 'High belief');
plot_mean_sem(time, evidence_low_belief_all, 'r', 'Low belief');
xline(0, ':');
xlabel('Time (s)');
ylabel('Decoder evidence for true context');
title('True-context neural evidence by HSI belief');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 4. True-context decoder evidence: high vs low entropy
%% ------------------------------------------------------------


subplot(3,3,4)
hold on;
plot_mean_sem(time, evidence_low_ent_all, 'k', 'Low entropy');
plot_mean_sem(time, evidence_high_ent_all, 'r', 'High entropy');
xline(0, ':');
xlabel('Time (s)');
ylabel('Decoder evidence for true context');
title('True-context neural evidence by HSI entropy');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 5. True-context decoder evidence: positive vs negative PE
%% ------------------------------------------------------------


subplot(3,3,5)
hold on;
plot_mean_sem(time, evidence_pos_pe_all, 'k', 'Strong unsigned PE');
plot_mean_sem(time, evidence_neg_pe_all, 'r', 'Weak unsigned PE');
xline(0, ':');
xlabel('Time (s)');
ylabel('Decoder evidence for true context');
title('True-context neural evidence by prediction error');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 6. Separate regression betas
%% ------------------------------------------------------------


subplot(3,3,6)
hold on;
plot_mean_sem(time, beta_belief_all, 'k', 'Belief');
plot_mean_sem(time, beta_entropy_all, 'r', 'Entropy');
plot_mean_sem(time, beta_pe_all, 'b', 'PE');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Regression beta');
title('Separate regressions: neural evidence ~ model variable');
legend('Location','best');
box off;

%% ------------------------------------------------------------
% 7. Joint regression betas
%% ------------------------------------------------------------


subplot(3,3,7)
hold on;
plot_mean_sem(time, beta_joint_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE');
legend('Location','best');
box off;


%% ------------------------------------------------------------
% 7. Joint regression betas, pe t-1
%% ------------------------------------------------------------


subplot(3,3,8)
hold on;
plot_mean_sem(time, beta_joint_lagPE_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_lagPE_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_lagPE_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE. t-1');
legend('Location','best');
box off;




figure;
subplot(2,2,1)
hold on
plot_mean_sem(time, beta_joint_correct_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_correct_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_correct_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE. CORRECT TRIALS');
legend('Location','best');
box off;

subplot(2,2,2)
hold on
plot_mean_sem(time, beta_joint_incorrect_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_incorrect_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_incorrect_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE. INCORRECT TRIALS');
legend('Location','best');
box off;


subplot(2,2,3)
hold on
plot_mean_sem(time, beta_joint_lag_correct_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_lag_correct_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_lag_correct_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE (t-1). CORRECT TRIALS');
legend('Location','best');
box off;

subplot(2,2,4)
hold on
plot_mean_sem(time, beta_joint_lag_incorrect_belief_all, 'k', 'Belief | entropy, PE');
plot_mean_sem(time, beta_joint_lag_incorrect_entropy_all, 'r', 'Entropy | belief, PE');
plot_mean_sem(time, beta_joint_lag_incorrect_pe_all, 'b', 'PE | belief, entropy');
yline(0, '--');
xline(0, ':');
xlabel('Time (s)');
ylabel('Partial regression beta');
title('Joint regression: neural evidence ~ belief + entropy + PE (t-1). INCORRECT TRIALS');
legend('Location','best');
box off;


%% ============================================================
% Optional: simple group-level t-tests at each timepoint
% Use cluster correction later if needed.
%% ============================================================

[h_belief, p_belief] = ttest(beta_joint_belief_all, 0);
[h_entropy, p_entropy] = ttest(beta_joint_entropy_all, 0);
[h_pe, p_pe] = ttest(beta_joint_pe_all, 0);

% Example uncorrected significant timepoints
sig_belief_uncorrected = p_belief < .05;
sig_entropy_uncorrected = p_entropy < .05;
sig_pe_uncorrected = p_pe < .05;


xpos = 1:8;

figure; hold on;
local_plot_mean_sem(xpos, evidence_by_pos_all, 'k', 'Neural evidence');
xlabel('Trial position within context');
ylabel('Mean decoder evidence, 100–500 ms');
title('True-context neural evidence across context block');
legend('Location','best');
box off;

figure; hold on;
local_plot_mean_sem(xpos, belief_by_pos_all, 'k', 'Belief');
local_plot_mean_sem(xpos, entropy_by_pos_all, 'r', 'Entropy');
xlabel('Trial position within context');
ylabel('Model variable');
title('HSI variables across context block');
legend('Location','best');
box off;

figure; hold on;
local_plot_mean_sem(xpos, evidence_correct_by_pos_all, 'k', 'Correct');
local_plot_mean_sem(xpos, evidence_incorrect_by_pos_all, 'r', 'Incorrect');
xlabel('Trial position within context');
ylabel('Mean decoder evidence, 100–500 ms');
title('True-context neural evidence by trial position and accuracy');
legend('Location','best');
box off;


[a,b,c,d] = ttest(evidence_by_pos_all,0);

%% cluster - neural evidence

figure('units','normalized','outerposition',[0 0 1 1]);
subplot(2,3,1)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = dec_acc_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    correct_incorrect{2}.individual(isubject,1,:)           = .33*ones(size(dec_acc_all(isubject,:)));
    %     correct_incorrect{2}.individual(isubject,1,:)           = explained_var_incorr(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'cmap', settings.colour_scheme_1(23,:),'alpha');
plot(time,m,'k','linewidth',2);
hold on

hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .333;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',20,'FontName','Arial')
xlabel('time (s)')
ylabel('Decoding accuracy')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(.33)


xlim([cfg.latency(1), cfg.latency(end)])




%% cluster - beta belief | PE and entropy

subplot(2,3,2)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = evidence_correct_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    %     correct_incorrect{2}.individual(isubject,1,:)           = zeros(size(beta_joint_pe_all(isubject,:)));
    correct_incorrect{2}.individual(isubject,1,:)           = evidence_incorrect_all(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 1000;

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual)-squeeze(correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'cmap', settings.colour_scheme_1(23,:),'alpha');
plot(time,m,'k','linewidth',2);
hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .013;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',20,'FontName','Arial')
xlabel('time (s)')
ylabel('Probability of correct context (corr-incorr)')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(0)

xlim([cfg.latency(1), cfg.latency(end)])



%% plot PE(t-1) for correct and incorrect



% m = mean(beta_joint_lag_correct_pe_all);
% s = std(beta_joint_lag_correct_pe_all)./sqrt(length(beta_joint_lag_correct_pe_all));
% boundedline(time, m,s, 'cmap', settings.colour_scheme_1(23,:),'alpha');
% plot(correct_incorrect{1, 1}.time  ,m,'Color',settings.colour_scheme_1(23,:),'linewidth',2);
% hold on
% m = mean(beta_joint_lag_incorrect_pe_all);
% s = std(beta_joint_lag_incorrect_pe_all)./sqrt(length(beta_joint_lag_incorrect_pe_all));
% boundedline(time, m,s, 'cmap', settings.colour_scheme_1(7,:),'alpha');
% plot(correct_incorrect{1, 1}.time  ,m,'Color',settings.colour_scheme_1(7,:),'linewidth',2);
% 
% 
% yline(0, '--');
% xline(0, ':');
% xline(2.5, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% box off;
% set(gca,'FontSize',22)



%% now calculate time of cluster and look at betas here

sig_idx     = Fieldtripstats.posclusterslabelmat<3 & Fieldtripstats.posclusterslabelmat>0;
% sig_idx     = Fieldtripstats.posclusterslabelmat==1;
toi_cluster = find(sig_idx);

% for current trial PE
beta_joint_correct_belief_avg = mean(beta_joint_correct_belief_all(:,toi_cluster),2);
beta_joint_correct_entropy_avg = mean(beta_joint_correct_entropy_all(:,toi_cluster),2);
beta_joint_correct_pe_avg = mean(beta_joint_correct_pe_all(:,toi_cluster),2);

beta_joint_incorrect_belief_avg = mean(beta_joint_incorrect_belief_all(:,toi_cluster),2);
beta_joint_incorrect_entropy_avg = mean(beta_joint_incorrect_entropy_all(:,toi_cluster),2);
beta_joint_incorrect_pe_avg = mean(beta_joint_incorrect_pe_all(:,toi_cluster),2);


[~,p_pe,~,stats_pe]             = ttest(beta_joint_correct_pe_avg,0);
[~,p_pe_incor,~,stats_pe_incor] = ttest(beta_joint_incorrect_pe_avg,0);

[~,p_belief,~,stats_belief]             = ttest(beta_joint_correct_belief_avg,0);
[~,p_belief_incor,~,stats_belief_incor] = ttest(beta_joint_incorrect_belief_avg,0);

[~,p_diff_pe,~,stats_diff_pe]             = ttest(beta_joint_correct_pe_avg,beta_joint_incorrect_pe_avg);
[~,p_diff_entropy,~,stats_diff_entropy]   = ttest(beta_joint_correct_entropy_avg,beta_joint_incorrect_entropy_avg);
[~,p_diff_belief,~,stats_diff_belief]     = ttest(beta_joint_correct_belief_avg,beta_joint_incorrect_belief_avg);




% for last trials PE
beta_joint_lag_correct_belief_avg = mean(beta_joint_lag_correct_belief_all(:,toi_cluster),2);
beta_joint_lag_correct_entropy_avg = mean(beta_joint_lag_correct_entropy_all(:,toi_cluster),2);
beta_joint_lag_correct_pe_avg = mean(beta_joint_lag_correct_pe_all(:,toi_cluster),2);

beta_joint_lag_incorrect_belief_avg = mean(beta_joint_lag_incorrect_belief_all(:,toi_cluster),2);
beta_joint_lag_incorrect_entropy_avg = mean(beta_joint_lag_incorrect_entropy_all(:,toi_cluster),2);
beta_joint_lag_incorrect_pe_avg = mean(beta_joint_lag_incorrect_pe_all(:,toi_cluster),2);


[~,p_pe,~,stats_pe]             = ttest(beta_joint_lag_correct_pe_avg,0);
[~,p_pe_incor,~,stats_pe_incor] = ttest(beta_joint_lag_incorrect_pe_avg,0);

[~,p_belief,~,stats_belief]             = ttest(beta_joint_lag_correct_belief_avg,0);
[~,p_belief_incor,~,stats_belief_incor] = ttest(beta_joint_lag_incorrect_belief_avg,0);

[~,p_diff_pe,~,stats_diff_pe]             = ttest(beta_joint_lag_correct_pe_avg,beta_joint_lag_incorrect_pe_avg);
[~,p_diff_entropy,~,stats_diff_entropy]   = ttest(beta_joint_lag_correct_entropy_avg,beta_joint_lag_incorrect_entropy_avg);
[~,p_diff_belief,~,stats_diff_belief]     = ttest(beta_joint_lag_correct_belief_avg,beta_joint_lag_incorrect_belief_avg);

mean(beta_joint_lag_correct_belief_avg)
mean(beta_joint_lag_incorrect_belief_avg)

mean(beta_joint_lag_correct_entropy_avg)
mean(beta_joint_lag_incorrect_entropy_avg)

mean(beta_joint_lag_correct_pe_avg)
mean(beta_joint_lag_incorrect_pe_avg)







%
% subplot(3,2,3)
% hold on
% plot_mean_sem(time, beta_joint_lag_correct_pe_all, 'k', 'PE | belief, entropy, correct trials');
% plot_mean_sem(time, beta_joint_lag_incorrect_pe_all, 'r', 'PE | belief, entropy, incorrect trials');
% yline(0, '--');
% xline(0, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% title('Joint regression: neural evidence ~ belief + entropy + PE (t-1)');
% legend('Location','best');
% box off;
%
% subplot(3,2,4)
% hold on
% plot_mean_sem(time, beta_joint_lag_correct_belief_all, 'k', 'Belief | entropy, correct trials, PE');
% plot_mean_sem(time, beta_joint_lag_incorrect_belief_all, 'r', 'Belief | entropy, PE, incorrect trials');
% yline(0, '--');
% xline(0, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% title('Joint regression: neural evidence ~ belief + entropy + PE (t-1)');
% legend('Location','best');
% box off;

subplot(2,3,3)

N = 50;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


scattercorrect = scatter(.9, beta_joint_lag_correct_pe_avg, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(1.1, beta_joint_lag_incorrect_pe_avg, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(beta_joint_lag_correct_pe_avg);
fill(0.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(beta_joint_lag_incorrect_pe_avg);
fill(1.2 + (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)

for i = 1:N
    hold on;



    line([.9 1.1], [beta_joint_lag_correct_pe_avg(i, :), beta_joint_lag_incorrect_pe_avg(i, :)], 'Color', [0.5 0.5 0.5]);
end



hold on
set(gca,'TickDir','out')
ylabel('Partial beta regressors')
xticks([.7 1.3])
xticklabels({'Correct', 'Incorrect'})
hline(0)
xlabel('Trial type')
set(gca,'FontSize',22)
box off




%% cluster - entropy

subplot(2,2,3)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = evidence_low_ent_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    correct_incorrect{2}.individual(isubject,1,:)           = evidence_high_ent_all(isubject,:);
    %     correct_incorrect{2}.individual(isubject,1,:)           = explained_var_incorr(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual)-squeeze(correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'b');
plot(time,m,'k','linewidth',2);
hold on

hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .02;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('time (s)')
ylabel('neural evidence modulated by entropy')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(0)


xlim([cfg.latency(1), cfg.latency(end)])




%% cluster - belief

subplot(2,2,4)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = evidence_high_belief_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    correct_incorrect{2}.individual(isubject,1,:)           = evidence_low_belief_all(isubject,:);
    %     correct_incorrect{2}.individual(isubject,1,:)           = explained_var_incorr(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual)-squeeze(correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'b');
plot(time,m,'k','linewidth',2);
hold on

hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .02;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('time (s)')
ylabel('neural evidence modulated by belief')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(0)


xlim([cfg.latency(1), cfg.latency(end)])


