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

% smoothing options
settings.do_smoothdata          = 1; % use matlabs smoothdata function for running average
settings.smooth_win             = .1; % .100, [] running average time window in seconds;

settings.phase_names = {'rev'};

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

settings.theta     = 3:8;
settings.alphabeta = 9:30;
settings.gamma     = 40:100;

settings.z_score            = 0; % zscore original data
settings.noise_normalise    = 1;
settings.cocktail           = 1;
settings.withinclasscorrect = 0; % subtract within-condition distances from between-condition distances to isolate condition-specific components ( removes signal and noise unrelated to condition differences)

%% settings pca

settings.smooth_before_dim      = 1; % smooth Nans before doing dim reduction
settings.nu_time_points         = 100; % time of sliding window in ms
settings.prc_overlap            = .9; % perceptage overlap sliding window


% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};


%% first plot all models

figure('units','normalized','outerposition',[0 0 1 1]);

load dsm_1D_models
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

xpos = [.08 .25 .42 .59 .76];
ypos_1D = .72;
ypos_2D = .45;
w = .13;
h = .18;

tick_idx = [1 26 51 76 101];
tick_lab = {'111','211','311','411','511'};

for imodel = 1:numel(model_list)

    model_name = model_list{imodel};

    % ----------------------------
    % 1D RDM, first dimension
    % ----------------------------
    subplot('Position',[xpos(imodel) ypos_1D w h])

    A = dsm_1D_models.(model_name){1};
    n = size(A,1);

    [i,j] = ndgrid(1:n,1:n);
    A(i + j > n + 1) = NaN;

    imagesc(A,'AlphaData',~isnan(A));
    set(gca,'YDir','normal');

    xticks(tick_idx);
    xticklabels(tick_lab);
    xtickangle(90);

    yticks(tick_idx);
    yticklabels(tick_lab);

    set(gca,'TickDir','out');
    set(gca,'FontSize',14,'FontName','Arial');

    title(model_titles{imodel},'FontSize',16);

    if imodel == 1
        ylabel('1D stimuli');
    else
        yticklabels([]);
    end

    colormap(settings.colour_scheme_1);

    % ----------------------------
    % 2D RDM, first dimension pair
    % ----------------------------
    subplot('Position',[xpos(imodel) ypos_2D w h])

    A = dsm_2D_models.(model_name){1};
    n = size(A,1);

    [i,j] = ndgrid(1:n,1:n);
    A(i + j > n + 1) = NaN;

    imagesc(A,'AlphaData',~isnan(A));
    set(gca,'YDir','normal');

    xticks(tick_idx);
    xticklabels(tick_lab);
    xtickangle(90);

    yticks(tick_idx);
    yticklabels(tick_lab);

    set(gca,'TickDir','out');
    set(gca,'FontSize',14,'FontName','Arial');

    if imodel == 1
        ylabel('2D stimuli');
    else
        yticklabels([]);
    end

    colormap(settings.colour_scheme_1);
    box off
end

% Optional shared colourbar
cb = colorbar('Position',[.92 .45 .015 .45]);
ylabel(cb,'Model dissimilarity');



%% now plot results

load perf_1D_rsa_TF_all_models_025_050sec

perf_1D = perf_1D_rsa_TF_all_models_025_050sec;

numParticipants = size(perf_1D, 2);
participant_RT = cell(1, numParticipants);
participant_RT_incorr = cell(1, numParticipants);

for participant = 1:numParticipants
    participant_RT{participant} = arrayfun(@(x) x.RT, perf_1D{1, participant}.correct, 'UniformOutput', false);
    participant_RT_incorr{participant} = arrayfun(@(x) x.RT, perf_1D{1, participant}.incorrect, 'UniformOutput', false);
end
RT_correct_1D = cellfun(@mean, participant_RT);
RT_incorrect_1D = cellfun(@mean, participant_RT_incorr);

load perf_2D_rsa_TF_all_models_025_050sec

perf_2D = perf_2D_rsa_TF_all_models_025_050sec;


numParticipants = size(perf_2D, 2);
participant_RT = cell(1, numParticipants);
participant_RT_incorr = cell(1, numParticipants);

for participant = 1:numParticipants
    participant_RT{participant} = arrayfun(@(x) x.RT, perf_2D{1, participant}.correct, 'UniformOutput', false);
    participant_RT_incorr{participant} = arrayfun(@(x) x.RT, perf_2D{1, participant}.incorrect, 'UniformOutput', false);
end
RT_correct_2D = cellfun(@mean, participant_RT);
RT_incorrect_2D = cellfun(@mean, participant_RT_incorr);

RT_correct = (RT_correct_1D+RT_correct_2D)/2;
RT_incorrect = (RT_incorrect_1D+RT_incorrect_2D)/2;

%%
% ------------------------------------------------------------
% Combine 1D and 2D RSA results across subjects
% ------------------------------------------------------------

filename    = 'neuromag306cmb.lay';
cfg         = [];
cfg.layout  = filename;
layout      = ft_prepare_layout(cfg);

cfg        = [];
cfg.method = 'triangulation';
cfg.layout = layout;
neighbours = ft_prepare_neighbours(cfg);

model_names = fieldnames(perf_2D{1}.correct.models);

nSub = numel(settings.subjects);

timeaxis = linspace(2.5,4, ...
    size(perf_1D{1}.correct.models.(model_names{1}).attend.accuracy,2));

freqaxis = timeaxis;


correct_pow_models = struct();
incorrect_pow_models = struct();

correct_pow_all_models = struct();
incorrect_pow_all_models = struct();

correct_pow_1D_models = struct();
incorrect_pow_1D_models = struct();
correct_pow_2D_models = struct();
incorrect_pow_2D_models = struct();

correct_pow_all_1D_models = struct();
incorrect_pow_all_1D_models = struct();
correct_pow_all_2D_models = struct();
incorrect_pow_all_2D_models = struct();

correct_pow_all_1D_unattend_models = struct();
incorrect_pow_all_1D_unattend_models = struct();

correct_pow_1D_unattend_models = struct();
incorrect_pow_1D_unattend_models = struct();


correct_expansion_beta_models = struct();
incorrect_expansion_beta_models = struct();

correct_expansion_beta_all_models = struct();
incorrect_expansion_beta_all_models = struct();

correct_expansion_beta_unattend_all_models = struct();
incorrect_expansion_beta_unattend_all_models = struct();

correct_hsi_beta_all_models = struct();
incorrect_hsi_beta_all_models = struct();

correct_hsi_beta_1D_all_models = struct();
incorrect_hsi_beta_1D_all_models = struct();

correct_hsi_beta_2D_all_models = struct();
incorrect_hsi_beta_2D_all_models = struct();

correct_hsi_beta_1D_unattend_all_models = struct();
incorrect_hsi_beta_1D_unattend_all_models = struct();

for imodel = 1:numel(model_names)

    model_name = model_names{imodel};

    correct_pow = {};
    incorrect_pow = {};

    correct_pow_1D = {};
    incorrect_pow_1D = {};
    correct_pow_2D = {};
    incorrect_pow_2D = {};

    correct_pow_all = [];
    incorrect_pow_all = [];

    correct_pow_all_1D = [];
    incorrect_pow_all_1D = [];
    correct_pow_all_2D = [];
    incorrect_pow_all_2D = [];

    for isubject = 1:nSub

        C1 = perf_1D{isubject}.correct.models.(model_name);
        I1 = perf_1D{isubject}.incorrect.models.(model_name);

        CB1 = perf_1D{isubject}.correct.expansion_beta;
        IB1 = perf_1D{isubject}.incorrect.expansion_beta;

        correct_1D   = C1.attend.accuracy;
        incorrect_1D = I1.attend.accuracy;

        correct_1D_unattend   = C1.unattend.accuracy;
        incorrect_1D_unattend = I1.unattend.accuracy;

        C2 = perf_2D{isubject}.correct.models.(model_name);
        I2 = perf_2D{isubject}.incorrect.models.(model_name);

        CB2 = perf_2D{isubject}.correct.expansion_beta;
        IB2 = perf_2D{isubject}.incorrect.expansion_beta;

        % ------------------------------------------------------------
        % Common z-score across all beta maps
        % ------------------------------------------------------------

        beta_correct_combined = (CB1.attend + CB2.attend_1 + CB2.attend_2) / 3;
        beta_incorrect_combined = (IB1.attend + IB2.attend_1 + IB2.attend_2) / 3;

        beta_unattend_correct = CB1.unattend;
        beta_unattend_incorrect = IB1.unattend;

        all_beta_vals = [
            beta_correct_combined
            beta_incorrect_combined
            beta_unattend_correct
            beta_unattend_incorrect
            ];

        beta_mean = mean(all_beta_vals,'all','omitnan');
        beta_std  = std(all_beta_vals,0,'all','omitnan');

        beta_correct_combined_z = ...
            (beta_correct_combined - beta_mean) ./ beta_std;

        beta_incorrect_combined_z = ...
            (beta_incorrect_combined - beta_mean) ./ beta_std;

        beta_unattend_correct_z = ...
            (beta_unattend_correct - beta_mean) ./ beta_std;

        beta_unattend_incorrect_z = ...
            (beta_unattend_incorrect - beta_mean) ./ beta_std;

        correct_expansion_beta_all(isubject,:,:) = ...
            beta_correct_combined_z;

        incorrect_expansion_beta_all(isubject,:,:) = ...
            beta_incorrect_combined_z;

        correct_expansion_beta_unattend_all(isubject,:,:) = ...
            beta_unattend_correct_z;

        incorrect_expansion_beta_unattend_all(isubject,:,:) = ...
            beta_unattend_incorrect_z;


        HB1_c = perf_1D{isubject}.correct.hsi_expansion_beta;
        HB1_i = perf_1D{isubject}.incorrect.hsi_expansion_beta;

        HB2_c = perf_2D{isubject}.correct.hsi_expansion_beta;
        HB2_i = perf_2D{isubject}.incorrect.hsi_expansion_beta;

        correct_hsi_1D = HB1_c.attend;
        incorrect_hsi_1D = HB1_i.attend;

        correct_hsi_1D_unattend = HB1_c.unattend;
        incorrect_hsi_1D_unattend = HB1_i.unattend;

        correct_hsi_2D = HB2_c.accuracy;
        incorrect_hsi_2D = HB2_i.accuracy;

        correct_hsi_combined = mean(cat(4, correct_hsi_1D, correct_hsi_2D), 4, 'omitnan');
        incorrect_hsi_combined = mean(cat(4, incorrect_hsi_1D, incorrect_hsi_2D), 4, 'omitnan');

        % Optional subject-wise z-score across all HSI beta maps
        all_hsi_vals = [
            correct_hsi_combined(:)
            incorrect_hsi_combined(:)
            correct_hsi_1D_unattend(:)
            incorrect_hsi_1D_unattend(:)
            ];

        hsi_mu = mean(all_hsi_vals,'omitnan');
        hsi_sd = std(all_hsi_vals,0,'omitnan');

        correct_hsi_combined_z = (correct_hsi_combined - hsi_mu) ./ hsi_sd;
        incorrect_hsi_combined_z = (incorrect_hsi_combined - hsi_mu) ./ hsi_sd;

        correct_hsi_1D_z = (correct_hsi_1D - hsi_mu) ./ hsi_sd;
        incorrect_hsi_1D_z = (incorrect_hsi_1D - hsi_mu) ./ hsi_sd;

        correct_hsi_2D_z = (correct_hsi_2D - hsi_mu) ./ hsi_sd;
        incorrect_hsi_2D_z = (incorrect_hsi_2D - hsi_mu) ./ hsi_sd;

        correct_hsi_1D_unattend_z = (correct_hsi_1D_unattend - hsi_mu) ./ hsi_sd;
        incorrect_hsi_1D_unattend_z = (incorrect_hsi_1D_unattend - hsi_mu) ./ hsi_sd;

        correct_hsi_beta_all(isubject,:,:,:) = correct_hsi_combined_z;
        incorrect_hsi_beta_all(isubject,:,:,:) = incorrect_hsi_combined_z;

        correct_hsi_beta_1D_all(isubject,:,:,:) = correct_hsi_1D_z;
        incorrect_hsi_beta_1D_all(isubject,:,:,:) = incorrect_hsi_1D_z;

        correct_hsi_beta_2D_all(isubject,:,:,:) = correct_hsi_2D_z;
        incorrect_hsi_beta_2D_all(isubject,:,:,:) = incorrect_hsi_2D_z;

        correct_hsi_beta_1D_unattend_all(isubject,:,:,:) = correct_hsi_1D_unattend_z;
        incorrect_hsi_beta_1D_unattend_all(isubject,:,:,:) = incorrect_hsi_1D_unattend_z;



        correct_2D   = C2.accuracy;
        incorrect_2D = I2.accuracy;

        correct_combined = mean(cat(3, correct_1D, correct_2D), 3, 'omitnan');
        incorrect_combined = mean(cat(3, incorrect_1D, incorrect_2D), 3, 'omitnan');

        all_vals_combined = [correct_combined; incorrect_combined];
        all_vals_1D = [
            correct_1D
            incorrect_1D
            correct_1D_unattend
            incorrect_1D_unattend
            ];

        all_vals_2D       = [correct_2D; incorrect_2D];

        correct_z = (correct_combined - mean(all_vals_combined,'all','omitnan')) ./ ...
            std(all_vals_combined,0,'all','omitnan');

        incorrect_z = (incorrect_combined - mean(all_vals_combined,'all','omitnan')) ./ ...
            std(all_vals_combined,0,'all','omitnan');

        correct_1D_z = (correct_1D - mean(all_vals_1D,'all','omitnan')) ./ ...
            std(all_vals_1D,0,'all','omitnan');

        incorrect_1D_z = (incorrect_1D - mean(all_vals_1D,'all','omitnan')) ./ ...
            std(all_vals_1D,0,'all','omitnan');

        correct_2D_z = (correct_2D - mean(all_vals_2D,'all','omitnan')) ./ ...
            std(all_vals_2D,0,'all','omitnan');

        incorrect_2D_z = (incorrect_2D - mean(all_vals_2D,'all','omitnan')) ./ ...
            std(all_vals_2D,0,'all','omitnan');

        correct_1D_unattend_z = (correct_1D_unattend - mean(all_vals_1D,'all','omitnan')) ./ ...
            std(all_vals_1D,0,'all','omitnan');

        incorrect_1D_unattend_z = (incorrect_1D_unattend - mean(all_vals_1D,'all','omitnan')) ./ ...
            std(all_vals_1D,0,'all','omitnan');

        base = struct;
        base.label  = layout.label(1:end-2);
        base.dimord = 'chan_time';
        base.freq   = freqaxis;
        base.time   = timeaxis;

        correct_pow{1,isubject} = base;
        correct_pow{1,isubject}.powspctrm = correct_z;

        incorrect_pow{1,isubject} = base;
        incorrect_pow{1,isubject}.powspctrm = incorrect_z;

        correct_pow_1D{1,isubject} = base;
        correct_pow_1D{1,isubject}.powspctrm = correct_1D_z;

        incorrect_pow_1D{1,isubject} = base;
        incorrect_pow_1D{1,isubject}.powspctrm = incorrect_1D_z;

        correct_pow_1D_unattend{1,isubject} = base;
        correct_pow_1D_unattend{1,isubject}.powspctrm = correct_1D_unattend_z;

        incorrect_pow_1D_unattend{1,isubject} = base;
        incorrect_pow_1D_unattend{1,isubject}.powspctrm = incorrect_1D_unattend_z;

        correct_pow_all_1D_unattend(isubject,:,:) = correct_1D_unattend_z;
        incorrect_pow_all_1D_unattend(isubject,:,:) = incorrect_1D_unattend_z;

        correct_pow_2D{1,isubject} = base;
        correct_pow_2D{1,isubject}.powspctrm = correct_2D_z;

        incorrect_pow_2D{1,isubject} = base;
        incorrect_pow_2D{1,isubject}.powspctrm = incorrect_2D_z;

        correct_pow_all(isubject,:,:) = correct_z;
        incorrect_pow_all(isubject,:,:) = incorrect_z;

        correct_pow_all_1D(isubject,:,:) = correct_1D_z;
        incorrect_pow_all_1D(isubject,:,:) = incorrect_1D_z;

        correct_pow_all_2D(isubject,:,:) = correct_2D_z;
        incorrect_pow_all_2D(isubject,:,:) = incorrect_2D_z;
    end

    correct_pow_models.(model_name) = correct_pow;
    incorrect_pow_models.(model_name) = incorrect_pow;

    correct_pow_1D_models.(model_name) = correct_pow_1D;
    incorrect_pow_1D_models.(model_name) = incorrect_pow_1D;

    correct_pow_1D_unattend_models.(model_name) = correct_pow_1D_unattend;
    incorrect_pow_1D_unattend_models.(model_name) = incorrect_pow_1D_unattend;

    correct_pow_all_1D_unattend_models.(model_name) = correct_pow_all_1D_unattend;
    incorrect_pow_all_1D_unattend_models.(model_name) = incorrect_pow_all_1D_unattend;

    correct_pow_2D_models.(model_name) = correct_pow_2D;
    incorrect_pow_2D_models.(model_name) = incorrect_pow_2D;

    correct_pow_all_models.(model_name) = correct_pow_all;
    incorrect_pow_all_models.(model_name) = incorrect_pow_all;

    correct_pow_all_1D_models.(model_name) = correct_pow_all_1D;
    incorrect_pow_all_1D_models.(model_name) = incorrect_pow_all_1D;

    correct_pow_all_2D_models.(model_name) = correct_pow_all_2D;
    incorrect_pow_all_2D_models.(model_name) = incorrect_pow_all_2D;

    correct_expansion_beta_all_models.(model_name) = correct_expansion_beta_all;
    incorrect_expansion_beta_all_models.(model_name) = incorrect_expansion_beta_all;

    correct_expansion_beta_unattend_all_models.(model_name) = correct_expansion_beta_unattend_all;
    incorrect_expansion_beta_unattend_all_models.(model_name) = incorrect_expansion_beta_unattend_all;


    correct_hsi_beta_all_models.(model_name) = correct_hsi_beta_all;
    incorrect_hsi_beta_all_models.(model_name) = incorrect_hsi_beta_all;

    correct_hsi_beta_1D_all_models.(model_name) = correct_hsi_beta_1D_all;
    incorrect_hsi_beta_1D_all_models.(model_name) = incorrect_hsi_beta_1D_all;

    correct_hsi_beta_2D_all_models.(model_name) = correct_hsi_beta_2D_all;
    incorrect_hsi_beta_2D_all_models.(model_name) = incorrect_hsi_beta_2D_all;

    correct_hsi_beta_1D_unattend_all_models.(model_name) = correct_hsi_beta_1D_unattend_all;
    incorrect_hsi_beta_1D_unattend_all_models.(model_name) = incorrect_hsi_beta_1D_unattend_all;
end


%%

settings.contrast = 'incorrect'; %incorrect unattend baseline
cstat = {};

cstat{1}.label               = layout.label(1:end-2);
cstat{1}.time                = freqaxis;
cstat{1}.individual          = correct_pow_all_models.extreme_expanded;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = incorrect_pow_all_models.extreme_expanded;

if strcmp(settings.contrast, 'unattend')
    cstat{2}.individual          = correct_pow_all_1D_unattend_models.centre_vs_edge;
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
cfg.clusteralpha        = .05;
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

figure('units','normalized','outerposition',[0 0 1 1]);

subplot(2,3,1)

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
    ft_topoplotER(cfg, statplot);

    cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];
end

% plot line plots of clusters

subplot(2,3,2)

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2)-mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

   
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
    title('difference - 1D and 2D correct vs incorrect')



    axis tight
    vline(2.5)
    hline(0)

end

% compare to 0 for correct and incorrect

[~,p_val,~, stat_correct] = ttest(squeeze(mean(mean(cstat{1}.individual(:,COI,TOI),2),3)));
[~,p_val,~, stat_incorrect] = ttest(squeeze(mean(mean(cstat{2}.individual(:,COI,TOI),2),3)));


% correlate with PE_theta

load PE_theta

dimensionality_change = mean(d(:,sigline==0),2);

[rho_PE_dim, p_PE_dim] = corr(dimensionality_change, PE_theta)


%% now use the significant time points to look at the other models
subplot(2,3,3)
hold on;

model_list = { ...
    'linear', ...
    'extreme_expanded', ...
    'salience_U', ...
    'extreme_vs_middle', ...
    'centre_vs_edge'};

legend_names = { ...
    'Linear', ...
    'Extreme Expanded', ...
    'Salience U', ...
    'Extreme vs Middle', ...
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

ylabel('Correct - Incorrect RSA');

% 
% yyaxis right
% 
% beta_trace = squeeze( ...
%     mean(correct_expansion_beta_all(:,COI,:),[1 2],'omitnan') - ...
%     mean(incorrect_expansion_beta_all(:,COI,:),[1 2],'omitnan'));
% 
% plot(cstat{1}.time, beta_trace, 'k-', 'LineWidth', 3);
% 
% ylabel('Correct - Incorrect expansion beta');



yline(0, '--k');

xlabel('Time (s)');
title('Model RSA time courses and expansion beta');

% legend([legend_names, {'Expansion beta'}], ...
%     'Location','bestoutside');

title('Model RSA time courses');

legend(legend_names, ...
    'Location','northeast');
colororder(parula(length(model_list)))

set(gca,'FontSize',18);
box off;
axis tight;




%% boxplot

subplot(2,3,4)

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
    'extreme_vs_middle', ...
    'centre_vs_edge', ...
    'salience_U'};

legend_names = { ...
    'Linear', ...
    'Extreme expanded', ...
    'Extreme vs middle', ...
    'Centre vs edge', ...
    'Salience U'};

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
    [~,p,~,stats] = ttest(d, 0, 'tail', 'right');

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

% ------------------------------------------------------------
% Expansion beta: correct - incorrect in same COI/TOI
% ------------------------------------------------------------
beta_d = squeeze( ...
    mean(correct_expansion_beta_all(:,COI,TOI),[2 3],'omitnan') - ...
    mean(incorrect_expansion_beta_all(:,COI,TOI),[2 3],'omitnan'));

[~,p_beta,~,stats_beta] = ttest(beta_d);

fprintf('Expansion beta: t(%d)=%.3f, p=%.5f\n', ...
    numel(beta_d)-1, stats_beta.tstat, p_beta);




hold on;

nModels_plot = nModels + 1;
xpos = 1:nModels_plot;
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

% ------------------------------------------------------------
% Add expansion beta as final raincloud
% ------------------------------------------------------------
y = beta_d;
y = y(~isnan(y));

x = nModels + 1;

[f, xi] = ksdensity(y);
f = f ./ max(f) .* density_width;

fill(x - f, xi, color2, ...
    'FaceAlpha', .30, ...
    'EdgeColor', 'none');

scatter(x + jitter_width*randn(size(y)), y, 65, ...
    'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', color2, ...
    'MarkerFaceAlpha', .35, ...
    'MarkerEdgeAlpha', .45);

mu = mean(y,'omitnan');
sem = std(y,'omitnan') ./ sqrt(numel(y));

plot([x-.18 x+.18], [mu mu], 'k-', 'LineWidth', 2.5);
plot([x x], [mu-sem mu+sem], 'k-', 'LineWidth', 2);

yline(0,'--k','LineWidth',1.2);

xlim([0.3 nModels_plot+0.7]);
ylim([-1.5 2]);
xticks(xpos);
xticklabels([legend_names, {'Expansion beta'}]);
xtickangle(35);

ylabel('Correct - Incorrect');
xlabel('Model / slope');
title('Model comparison and expansion slope in significant time window');


set(gca,'FontSize',18);
box off;



%%
% ------------------------------------------------------------
% Pairwise model comparisons
% ------------------------------------------------------------

subplot(2,3,5)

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


imagesc(triu(pairwise_t,1));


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


%% compare to shuffled baseline

load perf_1D_rsa_TF_all_models_025_050sec_shuffle

perf_1D_shuff = perf_1D_rsa_TF_all_models_025_050sec_shuffle;

load perf_2D_rsa_TF_all_models_025_050sec_shuffle

perf_2D_shuff = perf_2D_rsa_TF_all_models_025_050sec_shuffle;

%% ------------------------------------------------------------
% Shuffled-RDM baseline test
% Restrict to significant channels, test across full time window
% ------------------------------------------------------------

model_name = 'extreme_expanded';

% Empirical RSA: subjects x channels x time
emp_correct   = correct_pow_all_models.(model_name);
emp_incorrect = incorrect_pow_all_models.(model_name);

% Shuffled RSA null: subjects x channels x time x permutations
null_correct   = correct_null_all;
null_incorrect = incorrect_null_all;

nPerm = size(null_correct,4);

%------------------------------------------------------------
% Restrict to significant channels only
% ------------------------------------------------------------

emp_diff = squeeze( ...
    mean(emp_correct(:,COI,:),2,'omitnan') - ...
    mean(emp_incorrect(:,COI,:),2,'omitnan'));
% subjects x time

null_diff = squeeze( ...
    mean(null_correct(:,COI,:,:),2,'omitnan') - ...
    mean(null_incorrect(:,COI,:,:),2,'omitnan'));
% subjects x time x permutations

% ------------------------------------------------------------
% Null-normalise empirical correct-incorrect timecourse
% ------------------------------------------------------------

null_mu = squeeze(mean(null_diff,3,'omitnan'));     % subjects x time
null_sd = squeeze(std(null_diff,0,3,'omitnan'));    % subjects x time

zperm_diff = (emp_diff - null_mu) ./ null_sd;
% subjects x time

% ------------------------------------------------------------
% Empirical time-resolved t-statistic
% ------------------------------------------------------------

[~,~,~,stats_emp] = ttest(zperm_diff);
t_emp = squeeze(stats_emp.tstat);   % 1 x time

% ------------------------------------------------------------
% Cluster-forming threshold
% ------------------------------------------------------------

z_thresh = 1.96;

binary_emp = t_emp > z_thresh;

[clusts_emp, n_emp_clusts] = bwlabel(binary_emp);

emp_cluster_stats = zeros(n_emp_clusts,1);

for c = 1:n_emp_clusts
    emp_cluster_stats(c) = sum(t_emp(clusts_emp == c), 'omitnan');
end

if n_emp_clusts > 0
    max_emp_cluster_stat = max(emp_cluster_stats);
else
    max_emp_cluster_stat = 0;
end

% ------------------------------------------------------------
% Null max-cluster distribution
% ------------------------------------------------------------

max_null_cluster_stats = zeros(nPerm,1);

for iperm = 1:nPerm

    % Null difference for this permutation
    null_perm = squeeze(null_diff(:,:,iperm));  % subjects x time

    % Null-normalise this permutation relative to all permutations
    null_perm_z = (null_perm - null_mu) ./ null_sd;

    [~,~,~,stats_null] = ttest(null_perm_z);
    t_null = squeeze(stats_null.tstat);   % 1 x time

    binary_null = t_null > z_thresh;

    [clusts_null, n_null_clusts] = bwlabel(binary_null);

    cluster_stats = zeros(n_null_clusts,1);

    for c = 1:n_null_clusts
        cluster_stats(c) = sum(t_null(clusts_null == c), 'omitnan');
    end

    if n_null_clusts > 0
        max_null_cluster_stats(iperm) = max(cluster_stats);
    else
        max_null_cluster_stats(iperm) = 0;
    end
end

% ------------------------------------------------------------
% Permutation p-value
% ------------------------------------------------------------

p_max_cluster_null = mean(max_null_cluster_stats >= max_emp_cluster_stat);

fprintf('%s max empirical cluster statistic = %.4f\n', ...
    model_name, max_emp_cluster_stat);

fprintf('%s shuffled-RDM max-cluster p = %.5f\n', ...
    model_name, p_max_cluster_null);