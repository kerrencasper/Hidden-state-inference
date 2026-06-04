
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

settings.phases_beh         = {'localiser 1','dim learning','reward learning', 'serial reversal learning', 'localiser 2'};
settings.phases_beh_alt     = {'localiser1','dim_learning','reward_learning', 'ser_rev_learning', 'localiser2'};


settings.accuracy  = 0; % 0 = all trials, 1 =  only correct trials
settings.phases_eye         = {'loc1','dim','rew', 'rev', 'loc2'};
settings.phases_beh         = {'localiser 1','dim learning','reward learning', 'serial reversal learning', 'localiser 2'};
settings.phases_beh_alt     = {'localiser1','dim_learning','reward_learning', 'ser_rev_learning', 'localiser2'};
settings.dim_dimensions     = {'wheels', 'rear wing', 'window'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];


% behaviour



load behavioural_results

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




RT_behaviour          = results_plot.serial_reversal_learning.RT.avg.mean';
acc_beh = results_plot.serial_reversal_learning.acc.avg.mean';  

%% SVD - start with incorrect

load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf
load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf

SVD_1D = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf;
SVD_2D = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf;

perf = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf;


good  = ~cellfun(@isempty, SVD_1D);
Tcells = cellfun(@(s) s.table, SVD_1D(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

%% decoding

mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '1D blocks') & ...
       strcmp(allT.model_name,  '1D_5');

mask = logical(mask+mask1);

Tsel = allT(mask, :);

ED_1    = Tsel.khat;   % or grab your k̂_prop field
% ED_1    = Tsel.khat;   % or grab your k̂_prop field
Dec_1   = Tsel.dec_att1D;                             % from decode_attended_1D
Noise_1 = Tsel.splitHalfR;                   % or nTrialsUsed
[pr_1, p_1] = partialcorr(ED_1, Dec_1,Noise_1,'Rows','pairwise', 'Type','Pearson')


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_1(randperm(numel(ED_1))), Dec_1, Noise_1, ...
                             'Rows','pairwise','Type','Pearson');
end
z_1 = (pr_1 - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm_1 = mean(abs(pr_perm) >= abs(pr_1))



%% calculate means and sem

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

mean_corr = mean(M(:,3))
sem_corr = mean_corr/sqrt(size(M,1))

mean_khat = mean(M(:,2))
sem_khat = mean_khat/sqrt(size(M,1))




mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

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

mean_corr = mean(M(:,3))
sem_corr = mean_corr/sqrt(size(M,1))

mean_khat = mean(M(:,2))
sem_khat = mean_khat/sqrt(size(M,1))

%% now compared to shuffled

% 1D

subsetTag = '1D blocks';
modelName = '1D_5';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x2D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x2D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x2D'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x2D'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);

% 2D


subsetTag = '2D blocks';
modelName = '2D_25';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x2D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x2D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x2D'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x2D'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);


%% Now correct trials
load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff
load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff

SVD_1D = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff;
SVD_2D = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff;

perf = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff;

good  = ~cellfun(@isempty, SVD_1D);
Tcells = cellfun(@(s) s.table, SVD_1D(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

%% calculate means and sem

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




mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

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




% separate the first 1D axis
mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '1D_axis1_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '1D_axis1_5');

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


% separate the second 1D axis


mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '1D_axis2_5');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '1D_axis2_5');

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


%% now compared to shuffled

% 1D

subsetTag = '1D blocks';
modelName = '1D_5';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x1D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x1D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x1D'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x1D'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);

% 2D


subsetTag = '2D blocks';
modelName = '2D_25';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x2D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x2D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x2D'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x2D'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);



% 1D axes of 2D (combined)


subsetTag = '2D blocks';
modelName = '1D_axis1_5';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x2D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x2D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x1D_axis1'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x1D_axis1'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);



% second axis

subsetTag = '2D blocks';
modelName = '1D_axis2_5';
nPerm     = 1000;

good   = ~cellfun(@isempty, perf);
perfIx = find(good);

% -------- collect per-subject empirical (collapsed early+late) and null handles --------
r_emp  = [];                 % subject-level collapsed empirical
nullH  = struct('early',[],'late',[]);   % we’ll store per-subject null vectors in arrays of cells
nullH.early = cell(numel(perfIx),1);
nullH.late  = cell(numel(perfIx),1);

for i = 1:numel(perfIx)
    s  = perfIx(i);
    Ti = perf{s}.table;

    % empirical: take mean over early/late rows for this subset+model
    m = ismember(Ti.time_window, {'early','late'}) & ...
        strcmp(Ti.subset,      subsetTag) & ...
        strcmp(Ti.model_name,  modelName);

    r_emp(end+1,1) = mean(Ti.corr(m), 'omitnan');

    % nulls: try to get separate early/late; fall back to one vector
    ns = perf{s}.nulls;   % adjust if your nulls live elsewhere
    if isfield(ns,'x2D_early'), nullH.early{i} = ns.x2D_early(:); end
    if isfield(ns,'x2D_late'),  nullH.late{i}  = ns.x2D_late(:);  end
    if isempty(nullH.early{i}) && isfield(ns,'x1D_axis2'), nullH.early{i} = ns.x2D(:); end
    if isempty(nullH.late{i})  && isfield(ns,'x1D_axis2'), nullH.late{i}  = ns.x2D(:); end
end

% -------- group empirical (mean of subject means) --------
r_emp_group = mean(r_emp, 'omitnan');

% -------- permutation: draw one null per available window, average within subject --------
nSub = numel(r_emp);
rnull_group = nan(1, nPerm);

for b = 1:nPerm
    draw_sub = nan(nSub,1);
    for i = 1:nSub
        e = nullH.early{i};
        l = nullH.late{i};

        % draw per window if available
        de = NaN; dl = NaN;
        if ~isempty(e), de = e(randi(numel(e))); end
        if ~isempty(l), dl = l(randi(numel(l))); end

        % collapsed subject-level null = mean of available windows
        draw_sub(i) = mean([de, dl], 'omitnan');
    end
    rnull_group(b) = mean(draw_sub, 'omitnan');
end

% -------- z and permutation p (two-sided around null mean) --------
mu0    = mean(rnull_group,'omitnan');
sigma0 = std(rnull_group,[],'omitnan');
z_group = (r_emp_group - mu0) / sigma0;

valid  = ~isnan(rnull_group);
p_group = (sum(abs(rnull_group(valid) - mu0) >= abs(r_emp_group - mu0)) + 1) ...
          / (sum(valid) + 1);

fprintf('Collapsed early+late | %s | %s\n', subsetTag, modelName);
fprintf('Group mean(emp)=%.4f, z=%.3f, p_perm=%.4g (nSub=%d, nPerm=%d)\n', ...
        r_emp_group, z_group, p_group, nSub, nPerm);





%%

good = ~cellfun(@isempty, SVD_1D);

% pull each subject's table into a cell array
Tcells = cellfun(@(s) s.table, SVD_1D(good), 'UniformOutput', false);

% stack them
allT_1D = vertcat(Tcells{:});   % one long table


den = zeros(height(allT_1D),1);
den(contains(allT_1D.model_name,'1D')) = 5;
den(contains(allT_1D.model_name,'2D')) = 25;
den(contains(allT_1D.model_name,'3D')) = 27;

allT_1D.khat_prop = allT_1D.khat ./ den;     % proportion of levels represented


G_1D = groupsummary(allT_1D, {'time_window','subset','model_name'}, 'mean', {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm','nrmse_best','nrmse_khat'});
disp(G_1D(:,{'time_window','subset','model_name','mean_corr','mean_khat','mean_nCondsKept','mean_khat_prop','mean_p_perm','mean_z_perm','mean_nrmse_best','mean_nrmse_khat'}));



good = ~cellfun(@isempty, SVD_2D);

% pull each subject's table into a cell array
Tcells = cellfun(@(s) s.table, SVD_2D(good), 'UniformOutput', false);

% stack them
allT_2D = vertcat(Tcells{:});   % one long table


den = zeros(height(allT_2D),1);
den(contains(allT_2D.model_name,'1D')) = 5;
den(contains(allT_2D.model_name,'2D')) = 25;
den(contains(allT_2D.model_name,'3D')) = 27;

allT_2D.khat_prop = allT_2D.khat ./ den;     % proportion of levels represented


G_2D = groupsummary(allT_2D, {'time_window','subset','model_name'}, 'mean', {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm','nrmse_best','nrmse_khat'});
disp(G_2D(:,{'time_window','subset','model_name','mean_corr','mean_khat','mean_nCondsKept','mean_khat_prop','mean_p_perm','mean_z_perm','mean_nrmse_best','mean_nrmse_khat'}));


%% decoding

mask = strcmp(allT_1D.time_window, 'early') & ...
       strcmp(allT_1D.subset,      '1D blocks') & ...
       strcmp(allT_1D.model_name,  '1D_5');

mask1 = strcmp(allT_1D.time_window, 'late') & ...
       strcmp(allT_1D.subset,      '1D blocks') & ...
       strcmp(allT_1D.model_name,  '1D_5');

mask = logical(mask+mask1);

Tsel = allT_1D(mask, :);

ED_1    = Tsel.khat;   % or grab your k̂_prop field
% ED_1    = Tsel.khat;   % or grab your k̂_prop field
Dec_1   = Tsel.dec_att1D;                             % from decode_attended_1D
Noise_1 = Tsel.splitHalfR;                   % or nTrialsUsed
[pr_1, p_1] = partialcorr(ED_1, Dec_1,Noise_1,'Rows','pairwise', 'Type','Pearson')


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_1(randperm(numel(ED_1))), Dec_1, Noise_1, ...
                             'Rows','pairwise','Type','Pearson');
end
z_1 = (pr_1 - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm_1 = mean(abs(pr_perm) >= abs(pr_1))




% 2D axis of 2D

mask = strcmp(allT_2D.time_window, 'early') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '2D_25');

mask1 = strcmp(allT_2D.time_window, 'late') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '2D_25');

mask = logical(mask+mask1);


Tsel = allT_2D(mask, :);


% ED_2    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED_2    = Tsel.khat;   % or grab your k̂_prop field
Dec_2   = Tsel.dec_axis1;                             % from decode_attended_1D
Noise_2 = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED_2, Dec_2,Noise_2,'Rows','pairwise', 'Type','Pearson')


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_2(randperm(numel(ED_2))), Dec_2, Noise_2, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm = mean(abs(pr_perm) >= abs(pr))


% first 1D axis of 2D

mask = strcmp(allT_2D.time_window, 'early') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '1D_axis1_5');

mask1 = strcmp(allT_2D.time_window, 'late') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '1D_axis1_5');

mask = logical(mask+mask1);


Tsel = allT_2D(mask, :);


% ED_2    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED_2    = Tsel.khat;   % or grab your k̂_prop field
Dec_2   = Tsel.dec_axis1;                             % from decode_attended_1D
Noise_2 = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED_2, Dec_2,Noise_2,'Rows','pairwise', 'Type','Pearson')


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_2(randperm(numel(ED_2))), Dec_2, Noise_2, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm = mean(abs(pr_perm) >= abs(pr))


% Second 1D axis of 2D

mask = strcmp(allT_2D.time_window, 'early') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '1D_axis2_5');

mask1 = strcmp(allT_2D.time_window, 'late') & ...
       strcmp(allT_2D.subset,      '2D blocks') & ...
       strcmp(allT_2D.model_name,  '1D_axis2_5');

mask = logical(mask+mask1);

Tsel = allT_2D(mask, :);

% ED_3    = Tsel.khat ./ Tsel.nCondsKept;   % or grab your k̂_prop field
ED_3    = Tsel.khat;   % or grab your k̂_prop field
Dec_3   = Tsel.dec_axis2;                             % from decode_attended_1D
Noise_3 = Tsel.splitHalfR;                   % or nTrialsUsed
[pr, p] = partialcorr(ED_3, Dec_3,Noise_3,'Rows','pairwise', 'Type','Pearson')


nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_3(randperm(numel(ED_3))), Dec_3, Noise_3, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan');
p_perm = mean(abs(pr_perm) >= abs(pr));






Dec_2 = (Dec_2+Dec_3)/2;
Noise_2 = (Noise_2+Noise_3)/2;
ED_2D = (ED_2+ED_3);

[pr, p] = partialcorr(ED_2D, Dec_2,Noise_2,'Rows','pairwise', 'Type','Pearson')

nPerm = 1000; pr_perm = nan(nPerm,1);
for i=1:nPerm
    pr_perm(i) = partialcorr(ED_3(randperm(numel(ED_2D))), Dec_2, Noise_2, ...
                             'Rows','pairwise','Type','Pearson');
end
z = (pr - mean(pr_perm,'omitnan')) / std(pr_perm,[], 'omitnan')
p_perm = mean(abs(pr_perm) >= abs(pr))



%%
figure('units','normalized','outerposition',[0 0 1 1]);

h2 = subplot('Position', [.05, .68, .24, .22]);



% plot ED

settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_1 = settings.colour_scheme_1;


N = 50;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


% 1D

scatterincorrect = scatter(.3, ED_1(:,1),75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( ED_1(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 2D

scattercorrect = scatter(1.3, ED_2D(:,1), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( ED_2D(:,1));
fill(1.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on
set(gca,'TickDir','out')
xlabel('Trial type')
xticks([.2 1.2])
xticklabels({'1D','2D'})
set(gca,'FontSize',24)

ylabel('Effective dimensionality')
axis tight
range=axis;




ED_2 = (ED_2+ED_3);

% Define colors and labels
dotColor = [0 0 0]/255; % MATLAB default blue (#0072BD)
rois = {'1D', '2D'};
xlabels = {'Dimensionality','Dimensionality'};
ylabels = {'Feature Decoding Accuracy','Feature Decoding Accuracy'};

for i = 1:2
   
    if i == 1

h2 = subplot('Position', [.34, .68, .24, .22]);
        x = ED_1; y = Dec_1;
    else
        h2 = subplot('Position', [.63, .68, .24, .22]);
        x = ED_2; y = Dec_2;
    end

    % Scatter plot
    scatter(x, y, 40, 'filled', 'MarkerFaceColor', dotColor, 'MarkerEdgeColor', 'none');
    hold on;

    % Fit regression line
    lm = fitlm(x, y);
    xfit = linspace(min(x), max(x), 100);
    [yfit, yci] = predict(lm, xfit');
    plot(xfit, yfit, 'Color', dotColor, 'LineWidth', 2);
    fill([xfit fliplr(xfit)], [yci(:,1)' fliplr(yci(:,2)')], dotColor, ...
        'FaceAlpha', 0.2, 'EdgeColor', 'none');

    % Correlation (Spearman)
    if i == 1
        [rho, pval] = partialcorr(ED_1, Dec_1, Noise_1,'Rows','pairwise','Type','Pearson')
    else
        [rho, pval] = partialcorr(ED_2, Dec_2, Noise_2,'Rows','pairwise','Type','Pearson')
    end
    % Annotate rho and significance
    if pval < 0.001
        stars = '***';
    elseif pval < 0.01
        stars = '**';
    elseif pval < 0.05
        stars = '*';
    else
        stars = '';
    end
    text(0.02, 0.95, sprintf('\\rho = %.2f', rho), 'Units', 'normalized', 'FontSize', 16);

    % Axis settings
%     ylim([0.2 1.05]);
    xlim([min(x)-0.2, max(x)+0.2]);
    if i == 1
    hline = yline(0.2, '--', 'Color', [0.5 0.5 0.5]);
    text(max(x)-.60, 0.21, 'chance level', 'Color', [0.5 0.5 0.5], ...
        'FontSize', 16, 'HorizontalAlignment','right');
    else
    hline = yline(0.2, '--', 'Color', [0.5 0.5 0.5]);
    text(max(x)-.885, 0.21, 'chance level', 'Color', [0.5 0.5 0.5], ...
        'FontSize', 16, 'HorizontalAlignment','right');
    end

    box off; grid off;
    set(gca, 'TickDir', 'out', 'FontSize', 24);
    xlabel(xlabels{i}, 'FontSize', 24);
    ylabel(ylabels{i}, 'FontSize', 24);
    title(sprintf('%s', rois{i}), 'FontSize', 24);
end


%% RSA and MDS
load perf_geometry_2D_trials_0_4_sec

perf = perf_geometry_2D_trials_0_4_sec;

keep = ~cellfun(@isempty, perf);
P    = perf(keep);

% ---- helper: average two 1-row tables with matching vars ----
avg_tables = @(Ta,Tb) ...
    varfun(@(x,y) mean([x y],2,'omitnan'), ...
           table2array(Ta), table2array(Tb));  % internal; we’ll wrap properly below

% columns you want to average (must exist in both tables)
metric_vars = {'PS_mean','AxisSep','Ortho','ParTL','ParTR','ParBest'};

Trows = cell(numel(P),1);
for i = 1:numel(P)
    Te = P{i}.geom_table_early;   % 1-row table
    Tl = P{i}.geom_table_late;    % 1-row table

    % start from early (or late) row as a template for meta columns
    if ~isempty(Te)
        T0 = Te(1,:); 
    else
        T0 = Tl(1,:);
    end

    % average only the metric columns (NaN-safe)
    for v = 1:numel(metric_vars)
        vn = metric_vars{v};
        ve = []; vl = [];
        if ismember(vn, Te.Properties.VariableNames), ve = Te.(vn); end
        if ismember(vn, Tl.Properties.VariableNames), vl = Tl.(vn); end
        T0.(vn) = mean([ve, vl], 2, 'omitnan');
    end

    % mark the contrast (assumed same for early/late)
    T0.contrast = string('att_1_vs_att_2');
    Trows{i} = T0;
end

% stack: per-subject, averaged across windows
T_group = vertcat(Trows{:});


hold on
h2 = subplot('Position', [.05, .50, .11, .10]);


R = perf{1}.res_geom_late.att_1_vs_att_2.RSA.RDM_orthogonal;

R = R/max(R(:));

% --- Mask the upper triangle (set to NaN for white) ---
R_lower = tril(R,0);
R_lower(triu(true(size(R)),1)) = NaN;

% --- Plot ---

imagesc(R_lower, 'AlphaData', ~isnan(R_lower));  % NaNs become transparent (white)
% axis equal tight;
colormap(brewermap(30,'RdBu'));

caxis([min(R(:)) max(R(:))]);

% --- Label axes ---
nL = size(R,1)/2;                   % number of levels per attended axis
labs = [1:nL, 1:nL];                % 1–5 for both axes
set(gca, 'XTick', 1:numel(labs), 'YTick', 1:numel(labs));
set(gca, 'XTickLabel', ' ', 'YTickLabel', labs);
ylabel('Stimuli');


% --- Style: no box, white upper triangle ---
set(gca, 'Box','off', 'TickDir','out', 'FontSize',24, 'LineWidth',1);

% Overlay white patch to guarantee upper triangle is white
hold on;
mask = triu(true(size(R)),1);
[yy,xx] = find(mask);
for k = 1:numel(xx)
    patch(xx(k)+[-.5 .5 .5 -.5], yy(k)+[-.5 -.5 .5 .5], [1 1 1], ...
          'EdgeColor','none', 'FaceColor','w');
end


hold on
h2 = subplot('Position', [.17, .50, .11, .10]);

n = 5+5;
R = zeros(n);
R(1:5, 5+1:end) = 1;
R(5+1:end, 1:5) = 1;


% --- Mask the upper triangle (set to NaN for white) ---
R_lower = tril(R,0);
R_lower(triu(true(size(R)),1)) = NaN;

% --- Plot ---

imagesc(R_lower, 'AlphaData', ~isnan(R_lower));  % NaNs become transparent (white)
% axis equal tight;
colormap(brewermap(30,'RdBu'));

caxis([min(R(:)) max(R(:))]);

% --- Label axes ---
nL = size(R,1)/2;                   % number of levels per attended axis
labs = [1:nL, 1:nL];                % 1–5 for both axes
set(gca, 'XTick', 1:numel(labs), 'YTick', 1:numel(labs));
set(gca, 'XTickLabel', ' ', 'YTickLabel', ' ');


% --- Style: no box, white upper triangle ---
set(gca, 'Box','off', 'TickDir','out', 'FontSize',24, 'LineWidth',1);

% Overlay white patch to guarantee upper triangle is white
hold on;
mask = triu(true(size(R)),1);
[yy,xx] = find(mask);
for k = 1:numel(xx)
    patch(xx(k)+[-.5 .5 .5 -.5], yy(k)+[-.5 -.5 .5 .5], [1 1 1], ...
          'EdgeColor','none', 'FaceColor','w');
end




hold on
h2 = subplot('Position', [.05, .38, .11, .10]);

R = perf{1}.res_geom_late.att_1_vs_att_2.RSA.RDM_TL;

R = R/max(R(:));

% --- Mask the upper triangle (set to NaN for white) ---
R_lower = tril(R,0);
R_lower(triu(true(size(R)),1)) = NaN;

% --- Plot ---

imagesc(R_lower, 'AlphaData', ~isnan(R_lower));  % NaNs become transparent (white)
% axis equal tight;
colormap(brewermap(30,'RdBu'));

caxis([min(R(:)) max(R(:))]);

% --- Label axes ---
nL = size(R,1)/2;                   % number of levels per attended axis
labs = [1:nL, 1:nL];                % 1–5 for both axes
set(gca, 'XTick', 1:numel(labs), 'YTick', 1:numel(labs));
set(gca, 'XTickLabel', labs, 'YTickLabel', labs);
xlabel('Stimuli');
ylabel('Stimuli');

% --- Style: no box, white upper triangle ---
set(gca, 'Box','off', 'TickDir','out', 'FontSize',24, 'LineWidth',1);

% Overlay white patch to guarantee upper triangle is white
hold on;
mask = triu(true(size(R)),1);
[yy,xx] = find(mask);
for k = 1:numel(xx)
    patch(xx(k)+[-.5 .5 .5 -.5], yy(k)+[-.5 -.5 .5 .5], [1 1 1], ...
          'EdgeColor','none', 'FaceColor','w');
end


hold on
h2 = subplot('Position', [.17, .38, .11, .10]);

R = perf{1}.res_geom_late.att_1_vs_att_2.RSA.RDM_TR;
R = R/max(R(:));

% --- Mask the upper triangle (set to NaN for white) ---
R_lower = tril(R,0);
R_lower(triu(true(size(R)),1)) = NaN;

% --- Plot ---

imagesc(R_lower, 'AlphaData', ~isnan(R_lower));  % NaNs become transparent (white)
% axis equal tight;
colormap(brewermap(30,'RdBu'));

caxis([min(R(:)) max(R(:))]);

% --- Label axes ---
nL = size(R,1)/2;                   % number of levels per attended axis
labs = [1:nL, 1:nL];                % 1–5 for both axes
set(gca, 'XTick', 1:numel(labs), 'YTick', 1:numel(labs));
set(gca, 'XTickLabel', labs, 'YTickLabel', ' ');

xlabel('Stimuli');

% --- Style: no box, white upper triangle ---
set(gca, 'Box','off', 'TickDir','out', 'FontSize',24, 'LineWidth',1);

% Overlay white patch to guarantee upper triangle is white
hold on;
mask = triu(true(size(R)),1);
[yy,xx] = find(mask);
for k = 1:numel(xx)
    patch(xx(k)+[-.5 .5 .5 -.5], yy(k)+[-.5 -.5 .5 .5], [1 1 1], ...
          'EdgeColor','none', 'FaceColor','w');
end





%% RDM

hold on
h2 = subplot('Position', [.34, .38, .24, .22]);

barvals = [T_group.AxisSep, T_group.Ortho, T_group.ParBest];



settings.colour_scheme_1 = brewermap(30,'Oranges');
settings.colour_scheme_1 = settings.colour_scheme_1;


N = 50;
color1 = settings.colour_scheme_1(10, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(25, :); % Should also be a 1x3 vector

color3 = settings.colour_scheme_1(20, :); % Should also be a 1x3 vector


scatterincorrect = scatter(.3, barvals(:,1),75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( barvals(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)

hold on

scattercorrect = scatter(1.3, barvals(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( barvals(:,2));
fill(1.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

hold on


scattercorrect = scatter(2.3, barvals(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color3, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( barvals(:,3));
fill(2.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color3)


hold on
set(gca,'TickDir','out')
xlabel('Model')
xticks([.2 1.2 2.2])
xticklabels({'Axis Separation','Orthogonal', 'Parallel'})
set(gca,'FontSize',24)
hline = yline(0, '--', 'Color', [0.5 0.5 0.5]);

ylabel('Regression coefficient')
axis tight
range=axis;



%% MDS

hold on
h2 = subplot('Position', [.63, .38, .22, .22]);
hold on

contrast = 'att_1_vs_att_2';
use_linear_norm = true;   % <<< safer than min–max; set false to keep your 0–1 inputs
view_angle = [-35 18];    % camera angle

% ----------- Gather same-size RDMs -----------
keep_subj = ~cellfun(@isempty, perf);
L_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.labels;
G_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.whichset;

Rs = {};
for i = 1:numel(perf)
    if isempty(perf{i}), continue; end
    if ~isfield(perf{i}.res_geom_late.(contrast),'RDM'), continue; end
    if ~isfield(perf{i}.res_geom_late.(contrast).RDM,'neural_01_norm'), continue; end

    R = (perf{i}.res_geom_early.(contrast).RDM.neural_01+perf{i}.res_geom_late.(contrast).RDM.neural_01)/2;   % square (N×N)
    if isempty(R), continue; end

    % ensure symmetric with zero diagonal
    n = size(R,1);
    R = (R + R.')/2;
    R(eye(n)==1) = 0;

    if use_linear_norm
        % linear scale by mean off-diagonal (no nonlinear distortion)
        mask = ~eye(n);
        mu = mean(R(mask),'omitnan');
        if mu>0, R = R / mu; end
        R(eye(n)==1) = 0;
    end

    Rs{end+1} = R; %#ok<AGROW>
end

% enforce identical size across subjects
nList = cellfun(@(x) size(x,1), Rs);
modeN = mode(nList);
Rs = Rs(nList==modeN);
if isempty(Rs), error('No RDMs with matching size.'); end
N = modeN;

% group-average RDM
Rgroup = mean(cat(3, Rs{:}), 3, 'omitnan');
Rgroup = (Rgroup + Rgroup.')/2;      % symmetry guard
Rgroup(eye(N)==1) = 0;

% ----------- Classical MDS to 3D -----------
[Y, evals] = cmdscale(Rgroup);       % columns sorted by descending eigenvalue
pos = find(evals>eps*max(evals));
if numel(pos) < 3
    warning('Only %d positive dimensions; plotting available ones.', numel(pos));
end
k = min(3, numel(pos));
Y3 = Y(:,1:k);

% center & scale for display (optional, visualization only)
Y3 = Y3 - mean(Y3,1);
Y3 = Y3 ./ sqrt(sum(Y3.^2,'all'));

% variance explained (nice to report)
var_expl = evals(1:k) ./ sum(max(evals,0));   % fraction of positive-eig variance

% ----------- Prepare groups and ordering -----------
grp = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.whichset;   % ensure matches N
labs = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.labels;

% try to sort levels within each axis using numeric labels; fallback to as-is
try
    lev_num = cellfun(@str2double, labs); % adapt parser if labels differ
catch
    lev_num = (1:N)';                      % fallback
end

idxA = find(grp==1);
idxB = find(grp==2);
[~,oA] = sort(lev_num(idxA));
[~,oB] = sort(lev_num(idxB));
idxA = idxA(oA);
idxB = idxB(oB);

A = Y3(idxA,:);  LA = labs(idxA);
B = Y3(idxB,:);  LB = labs(idxB);

% ----------- Plot (mean only, 3D) -----------

cA = [0.10 0.45 0.80];   % blue
cB = [0.90 0.35 0.20];   % red

% lines + markers
plot3(A(:,1),A(:,2),A(:,3), '-','Color',cA,'LineWidth',2.25);
plot3(B(:,1),B(:,2),B(:,3), '-','Color',cB,'LineWidth',2.25);

scatter3(A(:,1),A(:,2),A(:,3), 65, 'MarkerFaceColor',cA,'MarkerEdgeColor','k','LineWidth',0.5);
scatter3(B(:,1),B(:,2),B(:,3), 65, 'MarkerFaceColor',cB,'MarkerEdgeColor','k','LineWidth',0.5);

% labels
for i = 1:numel(idxA)
    text(A(i,1)-.05,A(i,2),A(i,3), string(LA(i)), 'FontSize',10, 'Color','k');
end
for i = 1:numel(idxB)
    text(B(i,1)-.05,B(i,2),B(i,3), string(LA(i)), 'FontSize',10, 'Color','k');
end

axis equal; grid on; box on;
xlabel('MDS dim 1'); ylabel('MDS dim 2'); zlabel('MDS dim 3');
view(view_angle);
set(gca,'FontSize',24)




%% test 1D and 2D khat for correct vs incorrect trials

load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf

perf_incor = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_incor_trials_w_shuf;


load perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff


perf = perf_SVD_0_4_sec_1D_trials_log_reg_all_chan_with_shuff;

good  = ~cellfun(@isempty, perf);
Tcells = cellfun(@(s) s.table, perf(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

% calculate means and sem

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


mean_khat = mean(M(:,2))
sem_khat = mean_khat/sqrt(size(M,1))




good  = ~cellfun(@isempty, perf_incor);
Tcells = cellfun(@(s) s.table, perf_incor(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

% calculate means and sem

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

M_inco = [sidNum, Tout.khat, Tout.corr, Tout.p_perm, Tout.z_perm, Tout.khat_prop];


mean_khat_inco = mean(M_inco(:,2))
sem_khat_inco = mean_khat_inco/sqrt(size(M_inco,1))

[h_var, p_var] = vartest2(M(:,2), M_inco(:,2))

[h,p,ci,stats] = ttest2(M(:,2), M_inco(:,2), 'Vartype','unequal')


% 2D

good  = ~cellfun(@isempty, perf);
Tcells = cellfun(@(s) s.table, perf(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

% calculate means and sem

mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_5');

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


mean_khat = mean(M(:,2))
sem_khat = mean_khat/sqrt(size(M,1))




good  = ~cellfun(@isempty, perf_incor);
Tcells = cellfun(@(s) s.table, perf_incor(good), 'UniformOutput', false);
allT   = vertcat(Tcells{:});   % all subjects × (early/late) × models

% ---------- normalise khat to proportion ----------
den = zeros(height(allT),1);
den(contains(allT.model_name,'1D')) = 5;
den(contains(allT.model_name,'2D')) = 25;
den(contains(allT.model_name,'3D')) = 27;
allT.khat_prop = allT.khat ./ den;

% ---------- collapse early+late *within subject* ----------
% find subject column name
subjVar = 'subject';


metrics = {'corr','khat','nCondsKept','khat_prop','p_perm','z_perm', ...
           'nrmse_best','nrmse_khat','ll_best_per_elem','nTrialsUsed'};

% per-subject, per-(subset, model) mean across time_window (early/late)
T_within = groupsummary(allT, {subjVar,'subset','model_name'}, 'mean', metrics);

% ---------- group summary across subjects (now time-collapsed) ----------
G = groupsummary(T_within, {'subset','model_name'}, 'mean', ...
                 strcat('mean_', metrics));

% calculate means and sem

mask = strcmp(allT.time_window, 'early') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

mask1 = strcmp(allT.time_window, 'late') & ...
       strcmp(allT.subset,      '2D blocks') & ...
       strcmp(allT.model_name,  '2D_25');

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

M_inco = [sidNum, Tout.khat, Tout.corr, Tout.p_perm, Tout.z_perm, Tout.khat_prop];


mean_khat_inco = mean(M_inco(:,2))
sem_khat_inco = mean_khat_inco/sqrt(size(M_inco,1))

[h_var, p_var] = vartest2(M(:,2), M_inco(:,2))

[h,p,ci,stats] = ttest2(M(:,2), M_inco(:,2), 'Vartype','unequal')


