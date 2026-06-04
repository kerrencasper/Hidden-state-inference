function results = run_dimensionality_cvsvd_labelshuffle(data, varargin)
% RUN_DIMENSIONALITY_CVSVD_LABELSHUFFLE
% Same interface/label-building as run_dimensionality_cvsvd, but builds a
% NULL by shuffling labels *within each CV fold* prior to condition means.
%
% Usage example (mirror your real call):
%   results = run_dimensionality_cvsvd_labelshuffle(data, ...
%       'TimeWindow',[2.5 4], 'LateTrialsMin',2,'LateTrialsMax',8, ...
%       'NBins',3, 'NBins1D',5, 'NBins2D',3, ...
%       'KFolds',2, 'NRepeats',1, 'MinRepsPerCond',2, 'MaxK',25, ...
%       'RunIDField','context_id', 'StrictAttention',true, 'Verbose',false, ...
%       'BaselineWindow',[-0.5 -0.1], 'Stim2Onset',2.5, 'RNGSeed',1);

% -------------------- Parse inputs (aligned with main)
p = inputParser;
addParameter(p,'TimeWindow',[-1 0],@(x)isnumeric(x)&&numel(x)==2);
addParameter(p,'EarlyTrialsMax',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMin',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMax',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'NBins',3,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'NBins1D',[],@(x) isempty(x) || (isscalar(x)&&ismember(x,[3,5])));
addParameter(p,'NBins2D',[],@(x) isempty(x) || (isscalar(x)&&ismember(x,[3,5])));
addParameter(p,'StrictAttention',false,@islogical);

addParameter(p,'KFolds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2);
addParameter(p,'NRepeats',1,@(x)isnumeric(x)&&isscalar(x)&&x>=1);   % keep 1 for perm speed
addParameter(p,'MinRepsPerCond',2,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'MaxK',20,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'RunIDField','',@(s)ischar(s)||isstring(s));
addParameter(p,'BaselineWindow',[],@(x) isempty(x) || (isnumeric(x)&&numel(x)==2));
addParameter(p,'Stim2Onset',2.5,@(x) isnumeric(x)&&isscalar(x));    % aligns with main
addParameter(p,'RNGSeed',[],@(x) isempty(x) || isscalar(x));
addParameter(p,'Verbose',false,@islogical);
parse(p,varargin{:});
opt = p.Results;

if ~isempty(opt.RNGSeed), rng(opt.RNGSeed); end

% per-model bin counts
nb_global = opt.NBins;
nb1 = ifelse(isempty(opt.NBins1D), nb_global, opt.NBins1D);
nb2 = ifelse(isempty(opt.NBins2D), nb_global, opt.NBins2D);
nb3 = nb_global;                % 3D uses the global (e.g., 3 -> 27)


% -------------------- Extract/augment trialinfo (context_id)
trlinfo = cell2mat(data.trialinfo);
assert(isfield(trlinfo,'trial_nu_within_char'), 'trialinfo.trial_nu_within_char required.');
assert(isfield(trlinfo,'dimensions'),           'trialinfo.dimensions required.');
assert(isfield(trlinfo,'sec_stim_identity'),    'trialinfo.sec_stim_identity required.');
assert(isfield(trlinfo,'first_stim_identity'),  'trialinfo.first_stim_identity required.');

is_block_start = [trlinfo.trial_nu_within_char] == 1;
if ~isempty(is_block_start) && ~is_block_start(1), is_block_start(1) = true; end
context_id = cumsum(is_block_start);
for t = 1:numel(data.trialinfo)
    data.trialinfo{t}.is_block_start = is_block_start(t);
    data.trialinfo{t}.context_id     = context_id(t);
end
trlinfo = cell2mat(data.trialinfo);  % refresh with new fields

% -------------------- Time window & which stimulus' levels to use
ti = nearest(data.time,opt.TimeWindow(1)) : nearest(data.time,opt.TimeWindow(2));
if isempty(ti), error('Time window [%g %g] has no samples.', opt.TimeWindow(1), opt.TimeWindow(2)); end

if opt.TimeWindow(2) <= opt.Stim2Onset
    stim_field = 'first_stim_identity';
elseif opt.TimeWindow(1) >= opt.Stim2Onset
    stim_field = 'sec_stim_identity';
else
    win_mid = mean(opt.TimeWindow);
    stim_field = ternary(win_mid < opt.Stim2Onset, 'first_stim_identity', 'sec_stim_identity');
end

levels_dim_all = [trlinfo.(stim_field)];
if ~iscell(levels_dim_all), levels_dim_all = num2cell(levels_dim_all, 1); end

% -------------------- Early/late selection
trl_nu = [trlinfo.trial_nu_within_char];
sel = true(size(trl_nu));
if ~isempty(opt.EarlyTrialsMax), sel = sel & (trl_nu <= opt.EarlyTrialsMax); end
if ~isempty(opt.LateTrialsMin),  sel = sel & (trl_nu >= opt.LateTrialsMin);  end
if ~isempty(opt.LateTrialsMax),  sel = sel & (trl_nu <= opt.LateTrialsMax);  end
idx_time = find(sel);

% -------------------- Subsets (attended block type)
idx_1Dblk = find([trlinfo.dimensions]==1);
idx_2Dblk = find([trlinfo.dimensions]==2);
subsets(1).name = '1D blocks'; subsets(1).idx = intersect(idx_time, idx_1Dblk);
subsets(2).name = '2D blocks'; subsets(2).idx = intersect(idx_time, idx_2Dblk);
subsets(3).name = 'ALL trials'; subsets(3).idx = idx_time;

results = struct([]);

% -------------------- Per subset
for s = 1:numel(subsets)
    idx_win = subsets(s).idx(:)';
    tag_blk = subsets(s).name;

    if isempty(idx_win)
        if opt.Verbose, fprintf('%s: no trials.\n', tag_blk); end
        results(s).name = tag_blk; results(s).nTrials = 0; results(s).models = [];
        continue
    end

    % trial × features matrix (optionally with per-context baseline removed)
    X = squeeze(mean(data.trial(idx_win,:,ti),3));   % [trials × sensors]
    if ~isempty(opt.RunIDField) && isfield(trlinfo, opt.RunIDField)
        tmp = {trlinfo.(opt.RunIDField)}; if iscell(tmp), tmp = cell2mat(tmp); end
        runs_sub = tmp(idx_win);
        for r = unique(runs_sub(:))'
            ir = runs_sub == r;
            mu_r = mean(X(ir,:), 1);
            X(ir,:) = bsxfun(@minus, X(ir,:), mu_r);
        end
    end

    % optional per-trial baseline subtraction (e.g., [-0.5 -0.1])
    if ~isempty(opt.BaselineWindow)
        bi = nearest(data.time,opt.BaselineWindow(1)) : nearest(data.time,opt.BaselineWindow(2));
        if ~isempty(bi)
            X_base = squeeze(mean(data.trial(idx_win,:,bi), 3)); % [trials×sensors]
            X = X - X_base;
        end
    end

    ntr = size(X,1);
    if opt.Verbose, fprintf('%s: initial trials = %d\n', tag_blk, ntr); end

    % attended dims (digits) per trial
    att = zeros(ntr,2);
    for j = 1:ntr
        dcell = data.trialinfo{idx_win(j)}.digits;
        nums  = dcell(cellfun(@isnumeric, dcell));
        if numel(nums)==1
            att(j,1) = nums{1}; att(j,2) = 0;
        elseif numel(nums)==2
            att(j,1) = nums{1}; att(j,2) = nums{2};
        end
    end

    % 1D labels (raw 1..5 if nb1=5, else collapsed 1..3)
    labs1D = nan(ntr,1);
    for j = 1:ntr
        d = att(j,1);
        if d>=1 && d<=3
            lv = levels_dim_all{idx_win(j)};
            v  = lv(d);
            if isfinite(v) && v>=1 && v<=5
                labs1D(j) = map_level(v, nb1);
            end
        end
    end

    non_att_1D_1 = nan(ntr,1);
    non_att_1D_2 = nan(ntr,1);

    for j = 1:ntr
        % attended primary axis on this trial (1..3) or 0 if missing
        d_att = att(j,1);
        if d_att>=1 && d_att<=3
            lv = levels_dim_all{idx_win(j)};  % [x y z], each in 1..5
            % the two unattended axes in canonical ascending order
            other = setdiff([1 2 3], d_att, 'stable');  % e.g., if att=2 -> [1 3]
            v1 = lv(other(1));  % first non-attended axis
            v2 = lv(other(2));  % second non-attended axis
            if isfinite(v1) && v1>=1 && v1<=5, non_att_1D_1(j) = v1; end
            if isfinite(v2) && v2>=1 && v2<=5, non_att_1D_2(j) = v2; end
        end
    end

    % On 2D blocks these are not defined by design
    if strcmp(tag_blk,'2D blocks')
        non_att_1D_1(:) = NaN;
        non_att_1D_2(:) = NaN;
    end

    % 2D labels (canonical axis order: sort dims asc by index)
    labs2D = nan(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};
        if att(j,2)>0
            dims = sort(att(j,1:2));
            v1 = lv(dims(1)); v2 = lv(dims(2));
            if all(isfinite([v1 v2])) && all([v1 v2] >= 1 & [v1 v2] <= 5)
                a = map_level(v1, nb2); b = map_level(v2, nb2);
                labs2D(j) = (a-1)*nb2 + b;
            end
        elseif att(j,1)>=1 && att(j,1)<=3 && ~opt.StrictAttention
            allDims = [1 2 3];
            u = allDims(allDims~=att(j,1));
            dims = sort([att(j,1), u(1)]);
            v1 = lv(dims(1)); v2 = lv(dims(2));
            if all(isfinite([v1 v2])) && all([v1 v2] >= 1 & [v1 v2] <= 5)
                a = map_level(v1, nb2); b = map_level(v2, nb2);
                labs2D(j) = (a-1)*nb2 + b;
            end
        end
    end

    labs2D_12 = nan(ntr,1);
    labs2D_13 = nan(ntr,1);
    labs2D_23 = nan(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};  % [x y z] levels (1..5)

        % pair (1,2)
        a = map_level(lv(1), nb2); b = map_level(lv(2), nb2);
        if all(isfinite([a b])) && all([a b] >= 1 & [a b] <= nb2)
            labs2D_12(j) = (a-1)*nb2 + b;  % 1..nb2^2
        end

        % pair (1,3)
        a = map_level(lv(1), nb2); b = map_level(lv(3), nb2);
        if all(isfinite([a b])) && all([a b] >= 1 & [a b] <= nb2)
            labs2D_13(j) = (a-1)*nb2 + b;
        end

        % pair (2,3)
        a = map_level(lv(2), nb2); b = map_level(lv(3), nb2);
        if all(isfinite([a b])) && all([a b] >= 1 & [a b] <= nb2)
            labs2D_23(j) = (a-1)*nb2 + b;
        end
    end

    % 3D labels (canonical x,y,z; nb3 bins per dim)
    labs3D = nan(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};
        if all(isfinite(lv)) && all(lv>=1 & lv<=5)
            a = map_level(lv(1), nb3); b = map_level(lv(2), nb3); c = map_level(lv(3), nb3);
            labs3D(j) = (a-1)*(nb3*nb3) + (b-1)*nb3 + c;
        end
    end

    % ====== Per-axis 1D labels (always raw 1..5)
    labs1D_dim1 = nan(ntr,1);
    labs1D_dim2 = nan(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};  % [x y z], levels 1..5
        % axis for att(1)
        if att(j,1)>=1 && att(j,1)<=3
            v1 = lv(att(j,1));
            if isfinite(v1) && v1>=1 && v1<=5, labs1D_dim1(j) = v1; end
        end
        % axis for att(2) (only present on 2D trials)
        if att(j,2)>=1 && att(j,2)<=3
            v2 = lv(att(j,2));
            if isfinite(v2) && v2>=1 && v2<=5, labs1D_dim2(j) = v2; end
        end
    end

    % Respect StrictAttention
    if opt.StrictAttention
        if strcmp(tag_blk,'1D blocks')
            labs2D(:)      = NaN;
            labs1D_dim1(:) = NaN;  % there's no second attended axis in 1D blocks
            labs1D_dim2(:) = NaN;  % there's no second attended axis in 1D blocks
        elseif strcmp(tag_blk,'2D blocks')
            labs1D(:)      = NaN;  % keep plain 1D off for 2D blocks, but per-axis is fine
            non_att_1D_1(:) = NaN;
            non_att_1D_2(:) = NaN;
        end
    end

    if opt.StrictAttention
        if strcmp(tag_blk,'1D blocks')
            % keep only pairs that include the attended axis att(j,1)
            for j = 1:ntr
                a = att(j,1);
                if a==1
                    % keep 12 & 13, drop 23
                    labs2D_23(j) = NaN;
                elseif a==2
                    % keep 12 & 23, drop 13
                    labs2D_13(j) = NaN;
                elseif a==3
                    % keep 13 & 23, drop 12
                    labs2D_12(j) = NaN;
                else
                    % if no valid attended axis, drop all pairs
                    labs2D_12(j) = NaN; labs2D_13(j) = NaN; labs2D_23(j) = NaN;
                end
            end
        elseif strcmp(tag_blk,'2D blocks')
            % keep only the attended pair (canonical sorted)
            for j = 1:ntr
                if att(j,2)>0
                    dims = sort(att(j,1:2));
                    keep12 = dims(1)==1 && dims(2)==2;
                    keep13 = dims(1)==1 && dims(2)==3;
                    keep23 = dims(1)==2 && dims(2)==3;
                    if ~keep12, labs2D_12(j) = NaN; end
                    if ~keep13, labs2D_13(j) = NaN; end
                    if ~keep23, labs2D_23(j) = NaN; end
                else
                    % if trial has no 2nd attended dimension, drop all fixed pairs
                    labs2D_12(j) = NaN; labs2D_13(j) = NaN; labs2D_23(j) = NaN;
                end
            end
        end
    end

    % run IDs vector for this subset
    run_ids = [];
    if ~isempty(opt.RunIDField) && isfield(trlinfo, opt.RunIDField)
        tmp = {trlinfo.(opt.RunIDField)}; if iscell(tmp), tmp = cell2mat(tmp); end
        run_ids = tmp(idx_win);
    end

    % model defs
   model_defs = struct([]);
    model_defs(1).name   = sprintf('3D_%d', nb3^3);
    model_defs(1).labels = {labs3D};
    model_defs(1).ncond  = nb3^3;

    model_defs(2).name   = sprintf('2D_%d', nb2^2);
    model_defs(2).labels = {labs2D};
    model_defs(2).ncond  = nb2^2;

    model_defs(3).name   = sprintf('1D_%d', nb1);   % <<< will be '1D_5'
    model_defs(3).labels = {labs1D};
    model_defs(3).ncond  = nb1;


    % NEW: per-axis 1D models (like “x-axis” and “y-axis” in that paper)
    model_defs(4).name   = '1D_axis1_5';
    model_defs(4).labels = {labs1D_dim1};
    model_defs(4).ncond = 5;
    
    model_defs(5).name   = '1D_axis2_5';
    model_defs(5).labels = {labs1D_dim2};
    model_defs(5).ncond = 5;

    model_defs(6).name   = sprintf('2D_12_%d', nb2^2);
    model_defs(6).labels   = {labs2D_12};
    model_defs(6).ncond    = nb2^2;

    model_defs(7).name   = sprintf('2D_13_%d', nb2^2);
    model_defs(7).labels   = {labs2D_13};
    model_defs(7).ncond    = nb2^2;

    model_defs(8).name   = sprintf('2D_23_%d', nb2^2);
    model_defs(8).labels   = {labs2D_23};
    model_defs(8).ncond    = nb2^2;


    model_defs(9).name    = 'non_att_1D_1_5';
    model_defs(9).labels  = {non_att_1D_1};
    model_defs(9).ncond   = 5;

    model_defs(10).name   = 'non_att_1D_2_5';
    model_defs(10).labels = {non_att_1D_2};
    model_defs(10).ncond  = 5;


    % results container
    model_template = struct('name','', 'khat',NaN, 'corr',NaN, ...
                            'kcurve_mean',[], 'kcurve_sem',[], ...
                            'nTrialsUsed',NaN, 'nCondsKept',NaN);
    results(s).name    = tag_blk;
    results(s).nTrials = size(X,1);
    results(s).models  = repmat(model_template, 1, numel(model_defs));

    % per-model loop (with label sanitation and MinReps for THIS model)
    for m = 1:numel(model_defs)
        fam = model_defs(m);
        labs_model = fam.labels{1};
        valid = ~isnan(labs_model);
        Xc    = X(valid,:);
        labsc = labs_model(valid);
        run_c = [];
        if ~isempty(run_ids), run_c = run_ids(valid); end

        if isempty(labsc) || numel(unique(labsc)) < 2
            if opt.Verbose, fprintf('  %s: no valid labels, skipping.\n', fam.name); end
            continue
        end

        % sanitize labels to 1..ncond integers
        labsc = round(labsc(:));
        good  = isfinite(labsc) & labsc>=1 & labsc<=fam.ncond;
        if ~all(good)
            Xc    = Xc(good,:);
            labsc = labsc(good);
            if ~isempty(run_c), run_c = run_c(good); end
        end
        if isempty(labsc) || numel(unique(labsc)) < 2 || size(Xc,1) < max(8, 2*opt.KFolds)
            if opt.Verbose
                fprintf('  %s: too few trials/labels after sanitation (n=%d, nLabels=%d), skipping.\n', ...
                    fam.name, size(Xc,1), numel(unique(labsc)));
            end
            continue
        end

        % MinReps filter for THIS model only
        cnt   = accumarray(labsc, 1, [fam.ncond 1]);
        keepL = false(fam.ncond,1); keepL(cnt >= opt.MinRepsPerCond) = true;
        keep  = keepL(labsc);
        Xc    = Xc(keep,:); labsc = labsc(keep); if ~isempty(run_c), run_c = run_c(keep); end

        if size(Xc,1) < max(8, 2*opt.KFolds) || numel(unique(labsc)) < 2
            if opt.Verbose
                fprintf('  %s: too few after MinReps (n=%d, nLabels=%d), skipping.\n', ...
                    fam.name, size(Xc,1), numel(unique(labsc)));
            end
            continue
        end

        if opt.Verbose
            kept = accumarray(labsc,1,[fam.ncond 1]);
            fprintf('  %s: kept %d/%d conditions (median per-label %d), nTrials=%d\n', ...
                fam.name, sum(kept>0), fam.ncond, median(kept(kept>0)), size(Xc,1));
        end

        % ====== run shuffled-label CV-SVD ======
        [khat_mean, corr_mean, kcurve_mean, kcurve_sem...
            ,nrmse_best_mean, nrmse_khat_mean, ncurve_mean...
    , ncurve_sem, ll_best_mean, ll_khat_mean, llcurve_mean, llcurve_sem] = ...
            cvsvd_over_repeats_shuffled(Xc, labsc, fam.ncond, ...
                'KFolds', opt.KFolds, ...
                'NRepeats', opt.NRepeats, ...
                'MinRepsPerCond', opt.MinRepsPerCond, ...
                'MaxK', min([opt.MaxK, size(Xc,2), fam.ncond]), ...
                'RunIDs', run_c);

        % store
        results(s).models(m).name        = fam.name;
        results(s).models(m).khat        = khat_mean;
        results(s).models(m).corr        = corr_mean;
        results(s).models(m).kcurve_mean = kcurve_mean;
        results(s).models(m).kcurve_sem  = kcurve_sem;
        results(s).models(m).nTrialsUsed = size(Xc,1);
        results(s).models(m).nCondsKept  = sum(accumarray(labsc,1,[fam.ncond 1])>0);

          results(s).models(m).nrmse_best        = nrmse_best_mean;
        results(s).models(m).nrmse_khat        = nrmse_khat_mean;
        results(s).models(m).nrmse_curve_mean  = ncurve_mean;
        results(s).models(m).nrmse_curve_sem   = ncurve_sem;

        results(s).models(m).ll_best_per_elem  = ll_best_mean;
        results(s).models(m).ll_khat           = ll_khat_mean;
        results(s).models(m).ll_curve_mean     = llcurve_mean;
        results(s).models(m).ll_curve_sem      = llcurve_sem;

        if opt.Verbose
            fprintf('  %-6s  (NULL) best-k=%.2f   mean max r=%.3f\n', fam.name, khat_mean, corr_mean);
        end
    end
end
end

% ===================== Shuffled CV helper =================================
function [khat_corr_mean, corr_best_mean, kcurve_mean, kcurve_sem, ...
          nrmse_best_mean, khat_nrmse_mean, ncurve_mean, ncurve_sem, ...
          ll_best_mean, khat_ll_mean, llcurve_mean, llcurve_sem] = cvsvd_over_repeats_shuffled(X, labels, ncond, varargin)

p = inputParser;
addParameter(p,'KFolds',3);
addParameter(p,'NRepeats',1);
addParameter(p,'MinRepsPerCond',2);
addParameter(p,'MaxK',20);
addParameter(p,'RunIDs',[]);
parse(p,varargin{:});
opt = p.Results;

kmax_global   = min([opt.MaxK, size(X,2), ncond]);

all_kbest_corr = nan(opt.NRepeats*opt.KFolds,1);
all_rbest      = nan(opt.NRepeats*opt.KFolds,1);

all_kbest_nrmse = nan(opt.NRepeats*opt.KFolds,1);
all_nbest       = nan(opt.NRepeats*opt.KFolds,1);

all_kbest_ll   = nan(opt.NRepeats*opt.KFolds,1);
all_llbest     = nan(opt.NRepeats*opt.KFolds,1);

kcurve_accum = nan(kmax_global, opt.NRepeats*opt.KFolds);
ncurve_accum = nan(kmax_global, opt.NRepeats*opt.KFolds);
llcurve_accum= nan(kmax_global, opt.NRepeats*opt.KFolds);

row = 0;
for rep = 1:opt.NRepeats
    folds = assign_folds(labels, opt.KFolds, opt.MinRepsPerCond, opt.RunIDs);
    for f = 1:opt.KFolds
        row = row + 1;
        te = (folds==f); tr = ~te;

        % shuffle labels separately within train and test sets (preserve counts)
        lab_tr = labels(tr); lab_te = labels(te);
        lab_tr = lab_tr(randperm(numel(lab_tr)));
        lab_te = lab_te(randperm(numel(lab_te)));

        % cond means
        [B_fit, ~, map_fit] = cond_means(X(tr,:), lab_tr, ncond);
        [B_val, ~, map_val] = cond_means(X(te,:), lab_te, ncond);

        [~, ia, ib] = intersect(map_fit, map_val, 'stable');
        if isempty(ia), continue; end
        B_fit = B_fit(ia,:); B_val = B_val(ib,:);

        % train-based centering & scaling
        mu = mean(B_fit, 1);
        sd = std(B_fit, 0, 1); sd(sd==0) = 1;
        B_fit0 = bsxfun(@rdivide, bsxfun(@minus, B_fit, mu), sd);
        B_val0 = bsxfun(@rdivide, bsxfun(@minus, B_val, mu), sd);

        % SVD, evaluate k-curve
        [U,S,V] = svd(B_fit0, 'econ'); svals = diag(S);
        k_here  = min([kmax_global, size(B_fit0,1), size(B_fit0,2), numel(svals)]);
        if k_here < 1, continue; end

        rcurve = nan(kmax_global,1);
        ncurve = nan(kmax_global,1);
        llcurve = nan(kmax_global,1);

        for k = 1:k_here
          Sk       = diag(svals(1:k));
            Bhat_fit = U(:,1:k) * Sk * V(:,1:k)';                 % train
%             Bhat_val = (B_val0   * V(:,1:k)) * V(:,1:k)';         % validation

            % corr(k)
            %                     rcurve(k) = corr(Bhat_val(:), B_val0(:), 'type','Pearson','rows','complete');


%             Bhat = U(:,1:k) * Sk * V(:,1:k)'; % reconstruction in standardized space
            rcurve(k) = corr(Bhat_fit(:), B_val0(:), 'type','Pearson','rows','complete');

            % NRMSE(k)
%             E_val     = Bhat_val - B_val0;
            E_val     = Bhat_fit - B_val0;
            ncurve(k) = sqrt(mean(E_val(:).^2, 'omitnan'));

            % LL per element
            R_fit  = B_fit0 - Bhat_fit;
            %                     sigma2 = nanvar(R_fit(:), 1);

            sigma2 = max(nanvar(R_fit(:),1), 1e-12);

            if ~isfinite(sigma2) || sigma2 <= 0, sigma2 = NaN; end
            if isnan(sigma2)
                llcurve(k) = NaN;
            else
                %                         mse_val   = mean(E_val(:).^2, 'omitnan');
                mse_val = max(mean(E_val(:).^2,'omitnan'), 1e-12);
                llcurve(k)= -0.5*( log(2*pi*sigma2) + (mse_val / sigma2) );
            end
        end

        

        % pick best-k for each metric
        [ rbest, k_corr ] = max(rcurve, [], 'omitnan');
        [ nbest, k_nrmse ] = min(ncurve, [], 'omitnan');
        [ llbest, k_ll ]   = max(llcurve, [], 'omitnan');

        % store curves and bests
        kcurve_accum(:,row) = rcurve;
        ncurve_accum(:,row) = ncurve;
        llcurve_accum(:,row)= llcurve;

        all_kbest_corr(row) = k_corr;   
        all_rbest(row)  = rbest;
        all_kbest_nrmse(row)= k_nrmse;  
        all_nbest(row)  = nbest;
        all_kbest_ll(row)   = k_ll;     
        all_llbest(row) = llbest;

       
    end
end

% === Aggregate across repeats × folds ===
khat_corr_mean   = mean(all_kbest_corr, 'omitnan');
corr_best_mean   = mean(all_rbest,      'omitnan');
kcurve_mean      = mean(kcurve_accum,   2, 'omitnan');
kcurve_sem       = nanstd(kcurve_accum, 0, 2) ./ sqrt(sum(~isnan(kcurve_accum),2));

khat_nrmse_mean  = mean(all_kbest_nrmse, 'omitnan');
nrmse_best_mean  = mean(all_nbest,       'omitnan');
ncurve_mean      = mean(ncurve_accum,    2, 'omitnan');
ncurve_sem       = nanstd(ncurve_accum,  0, 2) ./ sqrt(sum(~isnan(ncurve_accum),2));

khat_ll_mean     = mean(all_kbest_ll,    'omitnan');
ll_best_mean     = mean(all_llbest,      'omitnan');
llcurve_mean     = mean(llcurve_accum,   2, 'omitnan');
llcurve_sem      = nanstd(llcurve_accum, 0, 2) ./ sqrt(sum(~isnan(llcurve_accum),2));

end

% ===================== Shared helpers (aligned with main) =================
function [B, keepC, map] = cond_means(X, labels, ncond)
% Returns:
%   B    : [nKeptConds × nFeatures]
%   keepC: logical(ncond,1) of kept conditions
%   map  : kept condition IDs (1..ncond) matching B rows
labels = round(labels(:));
labels(~isfinite(labels)) = [];
labels(labels<1 | labels>ncond) = [];   % safety
keepC = false(ncond,1);
uc = unique(labels);
keepC(uc) = true;
map = find(keepC);
B   = zeros(numel(map), size(X,2));
for i = 1:numel(map)
    c = map(i);
    B(i,:) = mean(X(labels==c,:), 1);
end
end

function folds = assign_folds(labels, K, ~, run_ids)
% Label-stratified folds; run-aware if run_ids provided.
n = numel(labels);
folds = zeros(n,1);
u = unique(labels(:))';

if isempty(run_ids)
    for i = 1:numel(u)
        idx = find(labels==u(i));
        if isempty(idx), continue; end
        order = idx(randperm(numel(idx)));
        seq   = repmat(1:K, 1, ceil(numel(order)/K));
        folds(order) = seq(1:numel(order));
    end
else
    run_ids = run_ids(:);
    for i = 1:numel(u)
        idx_lbl = find(labels==u(i)); if isempty(idx_lbl), continue; end
        runs = unique(run_ids(idx_lbl))';
        grp  = cell(numel(runs),1); gsz = zeros(numel(runs),1);
        for r = 1:numel(runs)
            grp{r} = idx_lbl(run_ids(idx_lbl)==runs(r));
            gsz(r) = numel(grp{r});
        end
        [~,ord] = sort(gsz,'descend'); grp = grp(ord);
        kptr = 1;
        for r = 1:numel(grp)
            folds(grp{r}) = kptr; kptr = kptr + 1; if kptr > K, kptr = 1; end
        end
        counts = histcounts(folds(idx_lbl), 1:K+1);
        miss   = find(counts==0);
        for mf = miss
            [~,bigf] = max(counts);
            take_from = idx_lbl(folds(idx_lbl)==bigf);
            t = min( max(1, floor(numel(take_from)/K)), numel(take_from) );
            move_idx = take_from(randperm(numel(take_from), t));
            folds(move_idx) = mf;
            counts = histcounts(folds(idx_lbl), 1:K+1);
        end
    end
end
if any(histcounts(folds,1:K+1)==0)
    seq = repmat(1:K, 1, ceil(n/K));
    folds = seq(1:n).';
end
end

function out = ifelse(cond,a,b)
if cond, out = a; else, out = b; end
end

function out = ternary(cond, a, b)
if cond, out = a; else, out = b; end
end

function q = map_level(lv, nb)
% lv in 1..5, nb is 3 or 5
if nb==5
    q = lv;                                % raw levels
elseif nb==3
    q = 1 + (lv>=3) + (lv>=4);             % collapse 1-2,3,4-5
else
    error('NBins must be 3 or 5');
end
end
