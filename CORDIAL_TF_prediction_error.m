
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
settings.path_functions     = '//Users/kerrenadmin/Desktop/Other_projects/Dimensionality_ripples_Casper_and_Bernhard/';

settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'ERP_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.path_functions,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.path_functions,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))

settings.colour_map = brewermap(30,'RdBu');

settings.colour_scheme_1 = brewermap(30,'RdBu');



%% TFR settings

settings.bs_correct             = 1; % 0 = none | 1 = % baseline change | 2 = zscore across time
settings.bs_period              = [2.5 5]; % for option 1 above

settings.TOI                    = [-1 5]; % time around onset
settings.TOI_select             = [2.5 5]; % time around onset
settings.fsample                = 250;
settings.timesteps              = (1/settings.fsample)*5; % for TFR
settings.FOI                    = [2:1:20];

settings.sqr_and_log = 1;
settings.theta     = 3:7;

settings.cycles                         = ceil(settings.FOI * 0.5); % ~ 500 ms for each frequency
settings.cycles(settings.cycles < 3)    = 3;

settings.TFR_padding = ceil(max((1./settings.FOI).*settings.cycles)/2); % to ensure sufficient time for spectral resolution is available


% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

% settings.channel = {'MEG2012+2013', 'MEG2022+2023', 'MEG2032+2033', 'MEG2042+2043', 'MEG2112+2113', 'MEG2122+2123', 'MEG2312+2313', 'MEG2332+2333', 'MEG2342+2343'};

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};

perf    = cell(1,numel(settings.subjects));

numWorkers = 3; %

parpool('local', numWorkers);

parfor isubject = 1:numel(settings.subjects)

    isubject
    tmp     = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data    = tmp.data_tmp;

    trlinfo = cell2mat(data.trialinfo);



    if settings.pick_channels == 1
        cfg                 = [];
        cfg.channel         = {'MEGGRAD'};
        data                = ft_preprocessing(cfg, data);

        if settings.combine_planar == 1
            cfg         = [];
            cfg.method  = 'sum';
            data        = ft_combineplanar(cfg,data);
        end

%         idx             = [trlinfo.trial_nu_within_char] < 3;
        
        cfg             = [];
%         cfg.trials      = idx;
        cfg.channel     = settings.frontal_channel;
        cfg.keeptrials  = 'yes';
        cfg.removemean  = 'no';

        data    = ft_timelockanalysis(cfg, data);

    elseif settings.pick_channels == 2
        cfg                 = [];
        cfg.channel         = {'MEGMAG'};
        data                = ft_preprocessing(cfg, data);

        cfg             = [];
        cfg.keeptrials  = 'yes';
        cfg.removemean  = 'no';
        data            = ft_timelockanalysis(cfg, data);

    end

    trlinfo = cell2mat(data.trialinfo);

    fsample = 1/(data.time(2)-data.time(1));
    cfg             = [];
    cfg.keeptrials  = 'yes';                            % tell fieldtrip to keep individual trial details, rather than averaging across all trials
    cfg.method      = 'wavelet';                        % specify the wavelet method
    cfg.taper       = 'hanning';
    cfg.pad         = 'nextpow2';
    cfg.width       = settings.cycles;                                % specify the number of wavelet cycles
    cfg.output      = 'pow';                            % specify the output (power spectrum here)
    cfg.foi         = settings.FOI;
    cfg.toi         = settings.TOI(1) : settings.timesteps : settings.TOI(2);
    tfr_data        = ft_freqanalysis(cfg, data);

    cfg                 = [];
    cfg.baseline        = [2 2.4];
    cfg.baselinetype    = 'relchange';
    tfr_data            = ft_freqbaseline(cfg,tfr_data);

    cfg         = [];
    cfg.latency = settings.TOI_select;
    tfr_data    = ft_selectdata(cfg,tfr_data);

    if settings.sqr_and_log == 1

    squared_power   = tfr_data.powspctrm.^2;
    log_power       = log(squared_power);

    theta_idx       = find(tfr_data.freq >= settings.theta(1) & tfr_data.freq <= settings.theta(end));
  
    TOI_idx = nearest(tfr_data.time,2.5):nearest(tfr_data.time,4.5);

    % Average across frequency bands and z-score
    z_theta     = squeeze(nanmean(zscore(log_power(:,:,theta_idx,TOI_idx), [],4),3));
   
    perf{isubject}.TF      = z_theta;
    perf{isubject}.trl_info = trlinfo;
    perf{isubject}.time = tfr_data.time(TOI_idx);
    
    else
%     pow = tfr_data.powspctrm;
%     imagesc(tfr_data.time,tfr_data.freq,squeeze(mean(pow(:,1,:,:))))
%     axis xy

    perf{isubject}.TF      = tfr_data.powspctrm;
    perf{isubject}.trl_info = trlinfo;
    perf{isubject}.time = tfr_data.time;
    end

%     clearvars -except perf settings isubject

end

delete(gcp);

return


%% PLOTTING


%% regression with PE of the model

filename    = 'neuromag306cmb.lay';
cfg         = [];
cfg.layout  = filename;
layout      = ft_prepare_layout(cfg);

chann_idx = ismember(layout.label(1:end-2),settings.frontal_channel);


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


%%

    
load /Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/computational_modelling/perf_HSI_action_all


 timeaxis = perf{1,1}.time;
 correct_trials         = [];
 incorrect_trials       = [];
 all_sub                = zeros(1,50);
 counter_sub = 1;

 for isubject = 1:numel(settings.subjects)

     trlinfo = perf{1, counter_sub}.trl_info;

     nu_trial = [trlinfo.number_trial];
     nu_trials_HSI = 1:length(perf_HSI{isubject}.pred_error);

     valid_trials = ismember(nu_trials_HSI, nu_trial); 
     pe_all = perf_HSI{isubject}.pred_error(valid_trials); % PE per trial

     rt_idx = [trlinfo.reaction_time]<1;
     trlinfo = trlinfo(rt_idx);
     data_ERP = perf{1, counter_sub}.TF(rt_idx,:,:,:);
     pe_all = pe_all(rt_idx,:);

    idx_trial   = find([trlinfo.trial_nu_within_char] < 9);
    trlinfo     = trlinfo(idx_trial);
    data_ERP    = data_ERP(idx_trial,:,:,:);
    pe_all      = pe_all(idx_trial); % matched PE


%     pe_all = zscore(pe_all);


     rt = round([trlinfo.reaction_time],2);

     %      for itrial = 1:length(trlinfo)
     %          rt_this_trial = rt(itrial)+2.5;
     %          idx_time = nearest(timeaxis,rt_this_trial):nearest(timeaxis,rt_this_trial+1);
     %          if length(idx_time) > 51
     %              idx_time = idx_time(1:51);
     %          elseif length(idx_time) < 51
     %              idx_time(end+1) = idx_time(end)+1;
     %          end
     %          data_to_extract(itrial,:,:) = data_ERP(itrial,:,idx_time);
     %      end
     %

     data_to_extract = [];
     for itrial = 1:length(trlinfo)
         rt_this_trial = rt(itrial) + 2.5;

         % Baseline window: 100 ms before RT
         idx_baseline = nearest(timeaxis, rt_this_trial - 0.1) : nearest(timeaxis, rt_this_trial);

         % Make sure baseline is long enough
         if length(idx_baseline) < 5
             warning('Short baseline for trial %d', itrial);
             continue
         end

         % Extract baseline mean per channel
         baseline = mean(data_ERP(itrial, :, idx_baseline), 3);

         % Define post-RT window
         idx_time = nearest(timeaxis, rt_this_trial-.2) : nearest(timeaxis, rt_this_trial + 1);
         if length(idx_time) > 61
             idx_time = idx_time(1:61);
         elseif length(idx_time) < 61
             idx_time(end+1) = idx_time(end) + 1;
         end

         % Extract post-RT data and apply baseline correction
%          data_to_extract(itrial,:,:) = data_ERP(itrial,:,idx_time) - baseline;
         data_to_extract(itrial,:,:) = data_ERP(itrial,:,idx_time);
     end


     for chan = 1:size(data_to_extract,2)
        for t = 1:size(data_to_extract,3)
            y = squeeze(data_to_extract(:, chan, t)); % ERP amplitude
            X = [ones(length(pe_all), 1), pe_all(:)];
            b = X \ y; % Linear regression
            beta_all(isubject, chan, t) = b(2); % Store slope of PE
        end
    end




 end

%%
cstat = {};

cstat{1}.label               = filtered_layout.label;
cstat{1}.time                = linspace(-.2, 1, size(beta_all,3));
cstat{1}.individual          = beta_all;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
% cstat{2}.individual          = incorrect_trials;
cstat{2}.individual = zeros(size(beta_all));

cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));

%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = filtered_layout.label;
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 1;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours_1;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(beta_all,1);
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
cfg.alpha       = .15;
cfg.layout      = filtered_layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%% positive cluster
latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [-.2 1];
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

    statplot                = Fieldtripstats;
    statplot.stat           = statplot.stat  .* msk1;
    statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
    statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
    statplot.dimord         = 'chan';
    cfg                     = [];
    cfg.colormap            = flipud(settings.colour_scheme_1);
    cfg.parameter           = 'stat';
    cfg.layout              = filtered_layout;
    % cfg.ylim = [4 20];
    cfg.zlim                = [-2 2];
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

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

    figure;
    boundedline(cstat{1}.time,m,s,'b','alpha');
    plot(cstat{1}.time,m,'b','linewidth',2);
    hold on

    d = squeeze(mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));


    boundedline(cstat{1}.time,m,s,'r','alpha');
    plot(cstat{1}.time,m,'r','linewidth',2);
    hold on

    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));

    sigline   = nan(1,numel(cstat{1, 1}.time));
    %         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
    sigline(TOI) = 0;

    plot(cstat{1, 1}.time,sigline,'r','linewidth',4);

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('Time in trial (s)')
    ylabel('Amplitude')
    set(gca,'TickDir','out')
    title('Theta power difference - Beta modulated')

    axis tight


    xlim([cfg.latency(1), cfg.latency(end)])

end


%% follow up on this to understand the signed and unsigned


timeaxis = perf{1,1}.time;
counter_sub = 1;

% Initialize group-level averages
group_avg_neg  = [];
group_avg_zero = [];
group_avg_pos  = [];

% Define your frontal channels (adjust if needed)
chan_labels =  Fieldtripstats.label;  % or however you store channel labels
chan_idx = chan_labels(COI);
frontal_chans = ismember(chan_labels,chan_idx);

for isubject = 1:numel(settings.subjects)

    trlinfo = perf{1, counter_sub}.trl_info;

    nu_trial = [trlinfo.number_trial];
    nu_trials_HSI = 1:length(perf_HSI{isubject}.pred_error);

    valid_trials = ismember(nu_trials_HSI, nu_trial); 
    pe_all = perf_HSI{isubject}.pred_error(valid_trials); % signed PE per trial

    rt_idx = [trlinfo.reaction_time]<1;
    trlinfo = trlinfo(rt_idx);
    data_ERP = perf{1, counter_sub}.TF(rt_idx,:,:,:);
    pe_all = pe_all(rt_idx,:);

    % Keep only early correct trials
    idx_trial   = find([trlinfo.trial_nu_within_char] < 9);
    trlinfo     = trlinfo(idx_trial);
    data_ERP    = data_ERP(idx_trial,:,:,:);
    pe_all      = pe_all(idx_trial); % matched PE

    rt = round([trlinfo.reaction_time],2);

    data_to_extract = [];
    keep_idx = [];

    for itrial = 1:length(trlinfo)
        rt_this_trial = rt(itrial) + 2.5;

        % Baseline window: 100 ms before feedback
        idx_baseline = nearest(timeaxis, rt_this_trial - 0.1) : nearest(timeaxis, rt_this_trial);
        if length(idx_baseline) < 5
            warning('Short baseline for trial %d', itrial);
            continue
        end

        % Define post-feedback window
        idx_time = nearest(timeaxis, rt_this_trial - 0.2) : nearest(timeaxis, rt_this_trial + 1);
        if length(idx_time) > 61
            idx_time = idx_time(1:61);
        elseif length(idx_time) < 61
            idx_time(end+1) = idx_time(end) + 1;
        end

        % Baseline correction
        baseline = mean(data_ERP(itrial, :, idx_baseline), 3);
        data_corrected = data_ERP(itrial,:,idx_time);

        data_to_extract(end+1,:,:) = data_corrected;
        keep_idx(end+1) = itrial;
    end

    % Match PE to kept trials
    pe_all = pe_all(keep_idx);

    % Bin by signed PE
    low_thresh  = prctile(pe_all, 33);
    high_thresh = prctile(pe_all, 67);

    neg_idx  = pe_all < low_thresh;
    zero_idx = pe_all >= low_thresh & pe_all <= high_thresh;
    pos_idx  = pe_all > high_thresh;

    % Average over frontal channels
    avg_neg  = squeeze(mean(mean(data_to_extract(neg_idx, frontal_chans, :), 1), 2));
    avg_zero = squeeze(mean(mean(data_to_extract(zero_idx, frontal_chans, :), 1), 2));
    avg_pos  = squeeze(mean(mean(data_to_extract(pos_idx, frontal_chans, :), 1), 2));

    group_avg_neg(isubject,:)  = avg_neg;
    group_avg_zero(isubject,:) = avg_zero;
    group_avg_pos(isubject,:)  = avg_pos;

end

% === Plot group-level time courses ===
mean_neg  = mean(group_avg_neg, 1);
mean_zero = mean(group_avg_zero, 1);
mean_pos  = mean(group_avg_pos, 1);

% Create time axis
t = linspace(-.2,1,length(mean_neg));

figure;
plot(t, mean_neg,  'b', 'LineWidth', 2); hold on;
plot(t, mean_zero, 'k', 'LineWidth', 2);
plot(t, mean_pos,  'g', 'LineWidth', 2);
legend({'Negative PE', 'Near-Zero PE', 'Positive PE'});
xlabel('Time (s)');
ylabel('Frontal EEG amplitude');
title('Frontal EEG by Signed PE Bins');
grid on;


% plot mean in TOI

TOI_hist = Fieldtripstats.time(TOI);
TOI_idx = arrayfun(@(t) nearest(Fieldtripstats.time, t), TOI_hist);

figure;
boxplot([mean(group_avg_neg(:,TOI_idx),2),mean(group_avg_zero(:,TOI_idx),2),mean(group_avg_pos(:,TOI_idx),2)])

[a,b,c,d] = ttest(mean(group_avg_pos(:,TOI_idx),2),mean(group_avg_neg(:,TOI_idx),2))



%% relate PE modulated ERP to behaviour
settings.accuracy  = 0; % 0 = all trials, 1 =  only correct trials
settings.phases_eye         = {'loc1','dim','rew', 'rev', 'loc2'};
settings.phases_beh         = {'localiser 1','dim learning','reward learning', 'serial reversal learning', 'localiser 2'};
settings.phases_beh_alt     = {'localiser1','dim_learning','reward_learning', 'ser_rev_learning', 'localiser2'};
settings.dim_dimensions     = {'wheels', 'rear wing', 'window'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];


load /Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/to_plot_paper/behavioural_results

main_result = behavioural_results;

results         = [];
results_plot    = [];
for iphases = 1:5 % all phases done separately, plotted in a 3 by 3 matrix

    for isubject = 1:length(settings.subjects)

        if iphases == 1 || iphases == 5

            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0

                idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  strcmp(main_result{1, isubject}.correct_response, "1") &  strcmp(main_result{1, isubject}.response, "blue"));
                main_result{1, isubject}.accuracy(idx) = 1;
            else

                idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  strcmp(main_result{1, isubject}.correct_response, "1") &  strcmp(main_result{1, isubject}.response, "blue"));
                main_result{1, isubject}.accuracy(idx) = 1;
            end

        elseif iphases == 2


            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  main_result{1, isubject}.accuracy == 1);
                else
                    idx = strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}));
                end
            else
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  main_result{1, isubject}.accuracy == 1);
                else
                    idx = strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases}));
                end
            end

        else

            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  main_result{1, isubject}.accuracy == 1 & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                else
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                end
            else
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  main_result{1, isubject}.accuracy == 1 & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                else
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                end
            end

        end

        data_tmp = main_result{1, isubject}(idx,:);

        % Modify the field name to make it valid
        field_name = regexprep(settings.phases_beh{iphases}, '[^a-zA-Z0-9_]', '_');

        % Create the necessary fields if they don't exist
        if ~isfield(results_plot, field_name)
            results_plot.(field_name) = struct();
        end

        if ~isfield(results_plot.(field_name), 'RT')
            results_plot.(field_name).RT = struct();
        end

        if ~isfield(results_plot.(field_name).RT, 'avg')
            results_plot.(field_name).RT.avg = struct();
        end


        if iphases == 2

            for idim = 1:length(settings.dim_dimensions)
                field_name_dim = regexprep(settings.dim_dimensions{idim}, '[^a-zA-Z0-9_]', '_');
                if ~isfield(results_plot.(field_name), (field_name_dim))
                    results_plot.(field_name).(field_name_dim) = struct();
                    if ~isfield(results_plot.(field_name).(field_name_dim),'RT')
                        results_plot.(field_name).(field_name_dim).RT = [];
                        results_plot.(field_name).(field_name_dim).acc = [];
                    end
                end
                idx = strcmp(data_tmp.dim_trained, settings.dim_dimensions{idim});
                if sum(idx) == 0
                    results_plot.dim_learning.(field_name_dim).acc(isubject,:) = NaN;
                    results_plot.dim_learning.(field_name_dim).RT(isubject,:)  = NaN;
                else
                    results_plot.dim_learning.(field_name_dim).acc(isubject,:) = mean(data_tmp.accuracy(idx));
                    results_plot.dim_learning.(field_name_dim).RT(isubject,:)  = mean(str2double(data_tmp.reaction_time(idx)));
                end
            end

        end


        % Assign the value
        results_plot.(field_name).RT.avg.mean(1, isubject) = nanmean(str2double(data_tmp.reaction_time));
        results_plot.(field_name).RT.avg.se(1,isubject)    = nanstd(str2double(data_tmp.reaction_time))/sqrt(length(data_tmp.reaction_time));
        results_plot.(field_name).acc.avg.mean(1,isubject) = nanmean(data_tmp.accuracy);
        results_plot.(field_name).acc.avg.se(1,isubject)   = nanstd(data_tmp.accuracy)/sqrt(length(data_tmp.accuracy));



        if iphases == 4
            % find all positions
            reward_structure    = data_tmp.reward_structure;


            to_add      = [];
            to_add_rt   = [];
            counter     = 0;
            for ipos = 1:8
                idx = data_tmp.trial_nu_within_char == ipos;

                if ipos == 1
                    idx_where = find(idx);
                    for inum = 1:length(idx_where)

                        if idx_where(inum) ~= 1
                            rew_str = data_tmp.reward_structure(idx_where(inum));
                            if ~strcmp(rew_str,data_tmp.reward_structure(idx_where(inum)-1))
                                counter             = counter +1;
                                to_add(counter)     = data_tmp.accuracy(idx_where(inum));
                                to_add_rt(counter)  = str2double(data_tmp.reaction_time(idx_where(inum)));
                            end
                            %                         else
                            %                             counter             = counter +1;
                            %                             to_add(counter)     = data_tmp.accuracy(idx_where(1));
                            %                             to_add_rt(counter)  = str2double(data_tmp.reaction_time(idx_where(1)));
                        end
                    end
                    results.(sprintf('%s%i', 'accuracy_',ipos))(isubject,:) = nanmean(to_add);
                    results.(sprintf('%s%i', 'rt_',ipos))(isubject,:)       = nanmean(to_add_rt);

                else
                    results.(sprintf('%s%i', 'accuracy_',ipos))(isubject,:) = nanmean(data_tmp.accuracy(idx));
                    results.(sprintf('%s%i', 'rt_',ipos))(isubject,:)       = nanmean(str2double(data_tmp.reaction_time(idx)));

                end
            end
        end

    end
end

mean(results_plot.dim_learning.acc.avg.mean)
std(results_plot.dim_learning.acc.avg.mean)/sqrt(length(results_plot.dim_learning.acc.avg.mean))


mean(results_plot.reward_learning.acc.avg.mean)
std(results_plot.reward_learning.acc.avg.mean)/sqrt(length(results_plot.reward_learning.acc.avg.mean))


data                = {};
data_loc_rt         = {};
data_loc_acc        = {};
data_rt_pos         = {};
data_dim_acc        = {};
data_dim_RT         = {};
data_acc_hypothesis = {};
data_acc            = {};

data_loc_rt{1, 1}   = results_plot.localiser_1.RT.avg.mean';
data_loc_rt{1, 2}   = results_plot.localiser_2.RT.avg.mean';
data_loc_acc{1, 1}  = results_plot.localiser_1.acc.avg.mean';
data_loc_acc{1, 2}  = results_plot.localiser_2.acc.avg.mean';
data_acc{1, 1}      = results_plot.serial_reversal_learning.acc.avg.mean';

data{1,1}          = results_plot.serial_reversal_learning.RT.avg.mean';

data_rt_pos{1, 1} = results.rt_1;
data_rt_pos{2, 1} = results.rt_2;
data_rt_pos{3, 1} = results.rt_3;
data_rt_pos{4, 1} = results.rt_4;
data_rt_pos{5, 1} = results.rt_5;
data_rt_pos{6, 1} = results.rt_6;
data_rt_pos{7, 1} = results.rt_7;
data_rt_pos{8, 1} = results.rt_8;

data_acc_pos{1, 1} = results.accuracy_1;
data_acc_pos{2, 1} = results.accuracy_2;
data_acc_pos{3, 1} = results.accuracy_3;
data_acc_pos{4, 1} = results.accuracy_4;
data_acc_pos{5, 1} = results.accuracy_5;
data_acc_pos{6, 1} = results.accuracy_6;
data_acc_pos{7, 1} = results.accuracy_7;
data_acc_pos{8, 1} = results.accuracy_8;


data_dim_acc{1, 1} = results_plot.dim_learning.wheels.acc;
data_dim_acc{1, 2} = results_plot.dim_learning.rear_wing.acc;
data_dim_acc{1, 3} = results_plot.dim_learning.window.acc;

data_dim_RT{1, 1} = results_plot.dim_learning.wheels.RT;
data_dim_RT{1, 2} = results_plot.dim_learning.rear_wing.RT;
data_dim_RT{1, 3} = results_plot.dim_learning.window.RT;


data_acc_hypothesis{1, 1} = results.accuracy_8;
data_acc_hypothesis{2, 1} = results.accuracy_1;
data_acc_hypothesis{3, 1} = results.accuracy_2;
data_acc_hypothesis{4, 1} = results.accuracy_3;
data_acc_hypothesis{5, 1} = results.accuracy_4;
data_acc_hypothesis{6, 1} = results.accuracy_5;


mean_beta = squeeze(mean(mean(beta_all(:,COI,TOI),3),2));

[r, p] = corr(data_acc{1,1}, mean_beta);

fprintf('r = %.3f, p = %.3f\n', r, p);
