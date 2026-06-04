function results = run_dimensionality_cvsvd(data, varargin)
% RUN_DIMENSIONALITY_CVSVD
% Cross-validated SVD dimensionality estimation comparing 1D vs 2D vs 3D hypotheses.
%
% Usage:
%   results = run_dimensionality_cvsvd(data, ...
%       'TimeWindow', [-1 0], ...         % or [2.5 4]
%       'EarlyTrialsMax', 2, ...           % use first <=2 trials in each block; [] to ignore
%       'NBins', 3, ...                    % binning per stimulus dimension (your bin3)
%       'KFolds', 3, ...                   % number of CV folds
%       'NRepeats', 20, ...                % repeats of CV for stability
%       'MinRepsPerCond', 2, ...           % minimum trials per condition per fold
%       'MaxK', 20, ...                    % max SVD rank to test (capped by min(size(B)))
%       'Verbose', true);
%
% Output (struct):
%   results(subset).name           - '1D blocks' | '2D blocks' | 'ALL trials'
%   results(subset).nTrials        - trials kept (same across models)
%   results(subset).models(m).name - '3D_27','2D_9','1D_3' (for NBins=3)
%   results(subset).models(m).khat - mean best-k across repeats×folds
%   results(subset).models(m).corr - mean max corr across repeats×folds
%   results(subset).models(m).kcurve_mean - mean corr(k) curve
%   results(subset).models(m).kcurve_sem  - sem corr(k) curve
%
% Notes:
% - Expects trialinfo to contain:
%     .dimensions              (1 or 2)  — attended block type
%     .sec_stim_identity       cell{trial} with a 1×3 vector of discrete levels (1..5)
%     .trial_nu_within_char    (integer) — trial index within block, used for "early" selection
% - If you have a run indicator (e.g., trialinfo.run, trialinfo.block_id), you can
%   pass it via the 'RunIDField' option so CV folds respect runs. Otherwise, folds are stratified by label.
%
% Kerren Newman, 2025 (adapted to your pipeline, CV-SVD following fMRI practice).

% -------------------- Parse inputs
p = inputParser;
addParameter(p,'TimeWindow',[-1 0],@(x)isnumeric(x)&&numel(x)==2);
addParameter(p,'EarlyTrialsMax',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMin',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMax',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'NBins',3,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'KFolds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2);
addParameter(p,'NRepeats',20,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'MinRepsPerCond',2,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'MaxK',20,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'RunIDField','',@(s)ischar(s)||isstring(s));
addParameter(p,'Verbose',true,@islogical);
addParameter(p,'NBins1D',[],@(x) isempty(x) || (isscalar(x)&&ismember(x,[3,5])));
addParameter(p,'NBins2D',[],@(x) isempty(x) || (isscalar(x)&&ismember(x,[3,5])));
addParameter(p,'StrictAttention',false,@islogical);


parse(p,varargin{:});
opt = p.Results;

nb_global = opt.NBins;          % controls 2D and 3D unless overridden
nb1 = ifelse(isempty(opt.NBins1D), nb_global, opt.NBins1D);
nb2 = ifelse(isempty(opt.NBins2D), nb_global, opt.NBins2D);
nb3 = nb_global;                % 3D uses the global (e.g., 3 -> 27)


trlinfo = cell2mat(data.trialinfo);
% 1) A block starts whenever trial_nu_within_char == 1
is_block_start = [trlinfo.trial_nu_within_char] == 1;

% (robustness) if the first trial isn't marked as 1, force it as a start
if ~isempty(is_block_start) && ~is_block_start(1)
    is_block_start(1) = true;
end

% 2) Cumulative block index: 1,1,1,...,2,2,2,... etc.
context_id = cumsum(is_block_start);

% 3) Write back into trialinfo (cell array of structs)
for t = 1:numel(data.trialinfo)
    data.trialinfo{t}.is_block_start = is_block_start(t);   % logical
    data.trialinfo{t}.context_id     = context_id(t);       % integer block id
end


% -------------------- Extract trialinfo

if ~isfield(trlinfo,'trial_nu_within_char')
    error('trialinfo.trial_nu_within_char is required for early/late selection.');
end
if ~isfield(trlinfo,'dimensions')
    error('trialinfo.dimensions (1 or 2) is required.');
end
if ~isfield(trlinfo,'sec_stim_identity')
    error('trialinfo.sec_stim_identity (cell of 1×3 levels) is required.');
end


% Assumes stim1 ~ [0..~2 s], stim2 ~ [~2..~4 s].
% Use first stim for early windows; second stim for late windows.
stim2_onset = 2.5;   % <-- set this to your true 2nd-stim onset (s)
if opt.TimeWindow(2) <= stim2_onset
    stim_field = 'first_stim_identity';
elseif opt.TimeWindow(1) >= stim2_onset
    stim_field = 'sec_stim_identity';
else
    % If the window straddles the boundary, use the majority part
    win_mid = mean(opt.TimeWindow);
    stim_field = ternary(win_mid < stim2_onset, 'first_stim_identity', 'sec_stim_identity');
end

% Fetch the levels for the chosen stimulus (1..5 per dimension)
trlinfo = cell2mat(data.trialinfo);
levels_dim_all = [trlinfo.(stim_field)];
if ~iscell(levels_dim_all), levels_dim_all = num2cell(levels_dim_all, 1); end

% small inline helper
    function out = ternary(cond, a, b)
        if cond
            out = a;
        else
            out = b;
        end
    end

% levels_dim_all = [trlinfo.sec_stim_identity];
if ~iscell(levels_dim_all); levels_dim_all = num2cell(levels_dim_all,1); end

% -------------------- Choose time window
ti = nearest(data.time,opt.TimeWindow(1)) : nearest(data.time,opt.TimeWindow(2));
if isempty(ti)
    error('Time window [%g %g] has no samples in data.time.', opt.TimeWindow(1), opt.TimeWindow(2));
end

% -------------------- Early/late selection
trl_nu = [trlinfo.trial_nu_within_char];
sel = true(size(trl_nu));
if ~isempty(opt.EarlyTrialsMax)
    sel = sel & (trl_nu <= opt.EarlyTrialsMax);
end
if ~isempty(opt.LateTrialsMin)
    sel = sel & (trl_nu >= opt.LateTrialsMin);
end
if ~isempty(opt.LateTrialsMax)
    sel = sel & (trl_nu <= opt.LateTrialsMax);
end
idx_time = find(sel);

% -------------------- Subsets (by attended block type)
idx_1Dblk = find([trlinfo.dimensions]==1);
idx_2Dblk = find([trlinfo.dimensions]==2);

subsets = struct([]);
subsets(1).name = '1D blocks';
subsets(1).idx  = intersect(idx_time, idx_1Dblk);
subsets(2).name = '2D blocks';
subsets(2).idx  = intersect(idx_time, idx_2Dblk);
subsets(3).name = 'ALL trials';
subsets(3).idx  = idx_time;


% Precompute trial × features matrix X for each subset when needed
results = struct([]);

for s = 1:numel(subsets)
    idx_win = subsets(s).idx(:)';
    tag_blk = subsets(s).name;

    if isempty(idx_win)
        if opt.Verbose, fprintf('%s: no trials in this window/selection.\n', tag_blk); end
        results(s).name = tag_blk;
        results(s).nTrials = 0;
        results(s).models = [];
        continue;
    end

    X   = squeeze(mean(data.trial(idx_win,:,ti),3));   % [trials × sensors]


    if ~isempty(opt.RunIDField) && isfield(trlinfo, opt.RunIDField)
        tmp = {trlinfo.(opt.RunIDField)}; if iscell(tmp), tmp = cell2mat(tmp); end
        runs_sub = tmp(idx_win);
        for r = unique(runs_sub(:))'
            ir = runs_sub == r;
            mu_r = mean(X(ir,:), 1);
            X(ir,:) = bsxfun(@minus, X(ir,:), mu_r);
        end
    end


    ntr = size(X,1);
    if opt.Verbose, fprintf('%s: initial trials = %d\n', tag_blk, ntr); end


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%% define labels %%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % Collapse mapping: 1–2→1, 3→2, 4–5→3
    nb     = 3;
    binfun = @(lv) 1 + (lv>=3) + (lv>=4);  % maps 1..5 -> 1..3



    % ====== Attended dims from digits (per trial)
    att = zeros(ntr,2);   % [first_dim, second_dim] (second_dim=0 for 1D)
    for j = 1:ntr
        dcell = data.trialinfo{idx_win(j)}.digits;     % e.g., {3,'b',1,'a'} or {2,'a'}
        nums  = dcell(cellfun(@isnumeric, dcell));
        if numel(nums)==1
            att(j,1) = nums{1};
            att(j,2) = 0;         % 1D
        elseif numel(nums)==2
            att(j,1) = nums{1};
            att(j,2) = nums{2};   % 2D (ordered)
        end
    end

    % ====== 1D labels (use raw 1..5 if nb1=5; else collapse to 1..3 if nb1=3)
    labs1D = nan(ntr,1);
    for j = 1:ntr
        d = att(j,1);                       % attended dim (1..3) or 0
        if d>=1 && d<=3
            lv = levels_dim_all{idx_win(j)};    % [x y z], expected 1..5
            v = lv(d);
            if isfinite(v) && v>=1 && v<=5      % guard bad/missing entries
                labs1D(j) = map_level(v, nb1);  % nb1=5 -> raw; nb1=3 -> collapsed
            else
                labs1D(j) = NaN;                % drop unusable trials
            end
        end
    end

    % ====== 2D labels (canonical axis order: (x,y), (x,z), or (y,z))
    labs2D = nan(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};              % [x y z]
        if att(j,2)>0
            % true 2D trial: take attended pair, but order canonically by axis index
            dims = sort(att(j,1:2));                  % ascending -> canonical
            a = map_level(lv(dims(1)), nb2);
            b = map_level(lv(dims(2)), nb2);
            labs2D(j) = (a-1)*nb2 + b;                % 1..nb2^2
        elseif att(j,1)>=1 && att(j,1)<=3
            % 1D trial but you still want a 2D label -> synthesize the pair
            allDims = [1 2 3];
            u = allDims(allDims~=att(j,1));
            dims = sort([att(j,1), u(1)]);            % pick lowest-index unattended, then canonical sort
            a = map_level(lv(dims(1)), nb2);
            b = map_level(lv(dims(2)), nb2);
            labs2D(j) = (a-1)*nb2 + b;                % 1..nb2^2
        end
    end

    % ====== 3D labels (always canonical x,y,z in that order; per-model bins = nb2 or nb1?)
    % Keep your existing 3D collapsed (nb_global) or make it configurable if you wish.

    labs3D = zeros(ntr,1);
    for j = 1:ntr
        lv = levels_dim_all{idx_win(j)};       % [x y z]
        a = map_level(lv(1), nb3);
        b = map_level(lv(2), nb3);
        c = map_level(lv(3), nb3);
        labs3D(j) = (a-1)*(nb3*nb3) + (b-1)*nb3 + c;   % 1..nb3^3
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

            if isfinite(v1) && v1>=1 && v1<=5
                non_att_1D_1(j) = map_level(v1, nb1);  % nb1=5 -> raw; nb1=3 -> collapsed
                %                 non_att_1D_1(j) = v1;
            end
            if isfinite(v2) && v2>=1 && v2<=5
                non_att_1D_2(j) = map_level(v2, nb1);  % nb1=5 -> raw; nb1=3 -> collapsed
                %                 non_att_1D_2(j) = v2;
            end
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

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


    run_ids = [];
    if ~isempty(opt.RunIDField)
        trlinfo = cell2mat(data.trialinfo);        % ensure fresh
        if isfield(trlinfo, opt.RunIDField)
            tmp = {trlinfo.(opt.RunIDField)};
            if iscell(tmp), tmp = cell2mat(tmp); end
            run_ids = tmp(idx_win);
        end
    end


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%% do decoding %%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   
    acc_att = NaN;
    acc_axis1 = NaN;
    acc_axis2 = NaN;
    acc_unatt_1= NaN;
    acc_unatt_2= NaN;
    y_att   = [];
    y_ax1     = [];
    y_ax2     = [];


    valid_att = ~isnan(labs1D);
    X_att = X(valid_att,:);
    y_att = labs1D(valid_att);
    runs_att = [];
    if ~isempty(run_ids)
        runs_att = run_ids(valid_att);
    end
    if numel(unique(y_att)) >= 2 && size(X_att,1) >= max(8, 2*opt.KFolds)
        acc_att = decode_attended_1D(X_att, y_att, runs_att, opt.KFolds);
    end


    % unattended 1D 1

    valid_att = ~isnan(non_att_1D_1);
    X_att = X(valid_att,:);
    y_att = non_att_1D_1(valid_att);
    runs_att = [];
    if ~isempty(run_ids)
        runs_att = run_ids(valid_att);
    end
    if numel(unique(y_att)) >= 2 && size(X_att,1) >= max(8, 2*opt.KFolds)
        acc_unatt_1 = decode_attended_1D(X_att, y_att, runs_att, opt.KFolds);
    end


    % unattended 1D 2

    valid_att = ~isnan(non_att_1D_2);
    X_att = X(valid_att,:);
    y_att = non_att_1D_2(valid_att);
    runs_att = [];
    if ~isempty(run_ids)
        runs_att = run_ids(valid_att);
    end
    if numel(unique(y_att)) >= 2 && size(X_att,1) >= max(8, 2*opt.KFolds)
        acc_unatt_2 = decode_attended_1D(X_att, y_att, runs_att, opt.KFolds);
    end

    % Optional: on 2D blocks you can also decode each attended axis separately
    valid_ax1 = ~isnan(labs1D_dim1);
    valid_ax2 = ~isnan(labs1D_dim2);

    if any(valid_ax1)
        X_ax1 = X(valid_ax1,:);
        y_ax1 = labs1D_dim1(valid_ax1);
        runs_ax1 = [];
        if ~isempty(run_ids)
            runs_ax1 = run_ids(valid_ax1);
        end
        if numel(unique(y_ax1)) >= 2 && size(X_ax1,1) >= max(8, 2*opt.KFolds)
            acc_axis1 = decode_attended_1D(X_ax1, y_ax1, runs_ax1, opt.KFolds);
        end
    end

    if any(valid_ax2)
        X_ax2 = X(valid_ax2,:);
        y_ax2 = labs1D_dim2(valid_ax2);
        runs_ax2 = [];
        if ~isempty(run_ids)
            runs_ax2 = run_ids(valid_ax2);
        end
        if numel(unique(y_ax2)) >= 2 && size(X_ax2,1) >= max(8, 2*opt.KFolds)
            acc_axis2 = decode_attended_1D(X_ax2, y_ax2, runs_ax2, opt.KFolds);
        end
    end


    % --- 2D joint decoding (e.g., 25 classes if nb2=5, or 9 if nb2=3)
    acc_2D      = NaN;
    chance_2D   = NaN;
    valid_2D    = ~isnan(labs2D);
    X_2D        = X(valid_2D,:);
    y_2D        = labs2D(valid_2D);
    runs_2D     = [];

    if ~isempty(run_ids)
        runs_2D = run_ids(valid_2D);
    end

    % require a few trials per class; if sparse, consider nb2=3
    if numel(unique(y_2D)) >= 2 && size(X_2D,1) >= max(8, 2*opt.KFolds)
        acc_2D = decode_multiclass(X_2D, y_2D, runs_2D, opt.KFolds, 2);
        chance_2D = 1/numel(unique(y_2D));  % coarse chance; BA is computed per-fold
    end

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


    % ====== Define ALL three models for EVERY subset (labels already built per trial)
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



    % ------------ Run CV-SVD per model family (PER-MODEL filtering)
    results(s).name    = tag_blk;
    results(s).nTrials = size(X,1);

    % Preallocate a homogeneous struct array so every element has the same fields
    model_template = struct('name','', 'khat',NaN, 'corr',NaN, ...
        'kcurve_mean',[], 'kcurve_sem',[], ...
        'nTrialsUsed',NaN, 'nCondsKept',NaN, ...
        'splitHalfR',NaN);
    results(s).models = repmat(model_template, 1, numel(model_defs));

    for m = 1:numel(model_defs)
        fam = model_defs(m);

        % ----- 1) Keep only trials with a valid label for THIS model
        labs_model = fam.labels{1};                % trialwise labels (NaN where undefined)
        valid = ~isnan(labs_model);
        Xc     = X(valid,:);                       % model-specific trial matrix
        labsc  = labs_model(valid);
        run_c  = [];
        if ~isempty(run_ids), run_c = run_ids(valid); end

        if isempty(labsc) || numel(unique(labsc)) < 2
            if opt.Verbose, fprintf('  %s: no valid labels, skipping.\n', fam.name); end
            continue
        end

        % --- Sanitize labels to be integers in [1..ncond] ---
        labsc = round(labsc(:));                          % enforce integer
        good  = isfinite(labsc) & labsc>=1 & labsc<=fam.ncond;
        if ~all(good)
            Xc    = Xc(good,:);
            labsc = labsc(good);
            if ~isempty(run_c), run_c = run_c(good); end
        end

        % still enough labels/trials?
        if isempty(labsc) || numel(unique(labsc)) < 2 || size(Xc,1) < max(8, 2*opt.KFolds)
            if opt.Verbose
                fprintf('  %s: too few trials/labels after label sanitation (n=%d, nLabels=%d), skipping.\n', ...
                    fam.name, size(Xc,1), numel(unique(labsc)));
            end
            continue
        end

        % ----- 2) Enforce MinRepsPerCond for THIS model only
        cnt    = accumarray(labsc, 1, [fam.ncond 1]);
        keepL  = false(fam.ncond,1); keepL(cnt >= opt.MinRepsPerCond) = true;
        keep   = keepL(labsc);                      % trialwise mask
        Xc     = Xc(keep,:);
        labsc  = labsc(keep);
        if ~isempty(run_c), run_c = run_c(keep); end

        if size(Xc,1) < max(8, 2*opt.KFolds) || numel(unique(labsc)) < 2
            if opt.Verbose
                fprintf('  %s: too few trials/labels after filtering (n=%d, nLabels=%d), skipping.\n', ...
                    fam.name, size(Xc,1), numel(unique(labsc)));
            end
            continue
        end

        % (Optional) quick summary of kept labels
        if opt.Verbose
            kept = accumarray(labsc,1,[fam.ncond 1]);
            fprintf('  %s: kept %d/%d conditions (median per-label %d), nTrials=%d\n', ...
                fam.name, sum(kept>0), fam.ncond, median(kept(kept>0)), size(Xc,1));
        end

        % ----- 3) Run CV-SVD (uses train-based centering & scaling; fold-wise k caps)
        [khat_mean, corr_mean, kcurve_mean, kcurve_sem...
            ,nrmse_best_mean, nrmse_khat_mean, ncurve_mean...
            , ncurve_sem, ll_best_mean, ll_khat_mean, llcurve_mean, llcurve_sem] = ...
            cvsvd_over_repeats(Xc, labsc, fam.ncond, ...
            'KFolds', opt.KFolds, ...
            'NRepeats', opt.NRepeats, ...
            'MinRepsPerCond', opt.MinRepsPerCond, ...
            'MaxK', min([opt.MaxK, size(Xc,2), fam.ncond]), ...
            'RunIDs', run_c);

        r_sh = split_half_labelcorr(Xc, labsc, fam.ncond, 100);
        if opt.Verbose
            fprintf('  %s: split-half r = %.3f\n', fam.name, r_sh);
        end

        % ----- 4) Store results
        results(s).models(m).name        = fam.name;
        results(s).models(m).khat        = khat_mean;
        results(s).models(m).corr        = corr_mean;
        results(s).models(m).kcurve_mean = kcurve_mean;
        results(s).models(m).kcurve_sem  = kcurve_sem;
        results(s).models(m).nTrialsUsed = size(Xc,1);
        results(s).models(m).nCondsKept  = sum(accumarray(labsc,1,[fam.ncond 1])>0);
        results(s).models(m).splitHalfR = r_sh;

        results(s).models(m).nrmse_best        = nrmse_best_mean;
        results(s).models(m).nrmse_khat        = nrmse_khat_mean;
        results(s).models(m).nrmse_curve_mean  = ncurve_mean;
        results(s).models(m).nrmse_curve_sem   = ncurve_sem;

        results(s).models(m).ll_best_per_elem  = ll_best_mean;
        results(s).models(m).ll_khat           = ll_khat_mean;
        results(s).models(m).ll_curve_mean     = llcurve_mean;
        results(s).models(m).ll_curve_sem      = llcurve_sem;


        if opt.Verbose
            fprintf('  %-6s  best-k=%.2f   mean max r=%.3f\n', fam.name, khat_mean, corr_mean);
        end
    end

    chance_att = NaN; chance_ax1 = NaN; chance_ax2 = NaN; chance_unatt_1 = NaN; chance_unatt_2 = NaN;
    if ~isempty(y_att), chance_att = 1/numel(unique(y_att)); end
    if ~isempty(y_att), chance_unatt_1 = 1/numel(unique(y_att)); end
    if ~isempty(y_att), chance_unatt_2 = 1/numel(unique(y_att)); end
    if ~isempty(y_ax1), chance_ax1 = 1/numel(unique(y_ax1)); end
    if ~isempty(y_ax2), chance_ax2 = 1/numel(unique(y_ax2)); end


    results(s).decoding.att1D_acc      = acc_att;
    results(s).decoding.att1D_aboveCh  = acc_att - chance_att;

    % unattended dimensions 1D
    results(s).decoding.unatt_1D_acc_1      = acc_unatt_1;
    results(s).decoding.unatt_1D_aboveCh_1  = acc_unatt_1 - chance_unatt_1;
    results(s).decoding.unatt_1D_acc_2      = acc_unatt_2;
    results(s).decoding.unatt_1D_aboveCh_2  = acc_unatt_2 - chance_unatt_2;

    results(s).decoding.axis1_acc      = acc_axis1;
    results(s).decoding.axis1_aboveCh  = acc_axis1 - chance_ax1;

    results(s).decoding.axis2_acc      = acc_axis2;
    results(s).decoding.axis2_aboveCh  = acc_axis2 - chance_ax2;

    results(s).decoding.twod_acc      = acc_2D;
    results(s).decoding.twod_aboveCh  = acc_2D - chance_2D;



end
% tiny helper
    function out = ifelse(cond, a, b)
        if cond, out = a; else, out = b; end
    end
end



% =============== Helper: repeated CV-SVD ==================================
function [khat_corr_mean, corr_best_mean, kcurve_mean, kcurve_sem, ...
    nrmse_best_mean, khat_nrmse_mean, ncurve_mean, ncurve_sem, ...
    ll_best_mean, khat_ll_mean, llcurve_mean, llcurve_sem] = cvsvd_over_repeats(X, labels, ncond, varargin)

p = inputParser;
addParameter(p,'KFolds',3);
addParameter(p,'NRepeats',20);
addParameter(p,'MinRepsPerCond',2);
addParameter(p,'MaxK',20);
addParameter(p,'RunIDs',[]);
parse(p,varargin{:});
opt = p.Results;

% global k cap for this call

kmax_global = min([opt.MaxK, size(X,2), ncond]);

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
        te = (folds==f);
        tr = ~te;

        % balance training data by label (optional but recommended)
        %         [Xtr_bal, labtr_bal, runtr_bal] = balance_by_label(X(tr,:), labels(tr), ncond, opt.RunIDs);
        %         [B_fit, ~, map_fit] = cond_means(Xtr_bal, labtr_bal, ncond);
        %         [B_val, ~, map_val] = cond_means(X(te,:),  labels(te),  ncond);

        [B_fit, ~, map_fit] = cond_means(X(tr,:), labels(tr), ncond);
        [B_val, ~, map_val] = cond_means(X(te,:), labels(te), ncond);

        [~, ia, ib] = intersect(map_fit, map_val, 'stable');
        if isempty(ia), continue; end

        B_fit = B_fit(ia,:);
        B_val = B_val(ib,:);

        %         % condition means for train/val
        %         [B_fit, map_fit] = cond_means(X(tr,:), labels(tr), ncond);
        %         [B_val, map_val] = cond_means(X(te,:), labels(te), ncond);
        %
        %         % align overlapping conditions
        %         [~, ia, ib] = intersect(map_fit, map_val, 'stable');
        %         % OLD:
        %         % if numel(ia) <= 1, continue
        %         % NEW (allow 1 overlapping condition; correlation is still well-defined):
        %         if isempty(ia)
        %             continue
        %         end
        %         B_fit = B_fit(ia,:);
        %         B_val = B_val(ib,:);

        % --- train-based centering & scaling ---
        mu = mean(B_fit, 1);
        sd = std(B_fit, 0, 1);
        sd(sd==0) = 1;
        B_fit0 = bsxfun(@rdivide, bsxfun(@minus, B_fit, mu), sd);
        B_val0 = bsxfun(@rdivide, bsxfun(@minus, B_val, mu), sd);

        % SVD and fold-wise k cap
        [U,S,V] = svd(B_fit0, 'econ');
        svals = diag(S);
        k_here = min([kmax_global, size(B_fit0,1), size(B_fit0,2), numel(svals)]);
        if k_here < 1
            continue
        end

        %         evaluate r(k), always as a vector length kmax_global (pad NaNs)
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


% =============== Helper: condition means matrix ===========================
function [B, keepC, map] = cond_means(X, labels, ncond)
% Returns:
%   B    : [nKeptConds × nFeatures] (rows are in ascending order of cond IDs)
%   keepC: logical(ncond,1) marking which original condition IDs are present
%   map  : vector of kept condition IDs (1..ncond) in the same order as rows of B

keepC = false(ncond,1);
uc = unique(labels(:));
uc(uc<1 | uc>ncond) = [];  % safety
keepC(uc) = true;

map = find(keepC);                     % e.g. [1 3 7 ...]
B   = zeros(numel(map), size(X,2));
for i = 1:numel(map)
    c = map(i);
    B(i,:) = mean(X(labels==c,:), 1);
end
end

% =============== Helper: fold assignment (stratified) =====================
function folds = assign_folds(labels, K, ~, run_ids)
% Label-stratified fold assignment (optionally run-aware).
% Ensures every fold gets examples of each label (as evenly as possible).

n = numel(labels);
folds = zeros(n,1);
u = unique(labels(:))';

if isempty(run_ids)
    % Simple: stratify by label
    for i = 1:numel(u)
        idx = find(labels==u(i));
        if isempty(idx), continue; end
        order = idx(randperm(numel(idx)));           % shuffle within label
        seq   = repmat(1:K, 1, ceil(numel(order)/K));
        folds(order) = seq(1:numel(order));
    end
else
    % Run-aware but still label-stratified
    run_ids = run_ids(:);
    for i = 1:numel(u)
        idx_lbl = find(labels==u(i));
        if isempty(idx_lbl), continue; end

        % groups of trials by run for this label
        runs = unique(run_ids(idx_lbl))';
        % sort groups descending by size to pack evenly
        grp = cell(numel(runs),1);
        gsz = zeros(numel(runs),1);
        for r = 1:numel(runs)
            grp{r} = idx_lbl(run_ids(idx_lbl)==runs(r));
            gsz(r) = numel(grp{r});
        end
        [~,ord] = sort(gsz,'descend');
        grp = grp(ord);

        % round-robin place groups across folds; if a run is huge we accept imbalance
        kptr = 1;
        for r = 1:numel(grp)
            folds(grp{r}) = kptr;
            kptr = kptr + 1; if kptr > K, kptr = 1; end
        end

        % If #runs < K, some folds may still have zero for this label; fix by splitting a few runs
        counts = histcounts(folds(idx_lbl), 1:K+1);
        miss   = find(counts==0);
        for mf = miss
            % take a few trials from the largest current fold for this label
            [~,bigf] = max(counts);
            take_from = idx_lbl(folds(idx_lbl)==bigf);
            t = min( max(1, floor(numel(take_from)/K)), numel(take_from) );
            move_idx = take_from(randperm(numel(take_from), t));
            folds(move_idx) = mf;
            counts = histcounts(folds(idx_lbl), 1:K+1);
        end
    end
end

% Final sanity: if any fold is empty overall, just cycle-assign everything (rare)
if any(histcounts(folds,1:K+1)==0)
    seq = repmat(1:K, 1, ceil(n/K));
    folds = seq(1:n).';
end
end

function r = split_half_labelcorr(X, labs, ncond, reps)
% Quick diagnostic: are condition means reproducible at all?
% X: [trials x sensors], labs: [trials x 1] in 1..ncond
if nargin<4, reps = 100; end
vals = nan(reps,1);
for t = 1:reps
    vals(t) = one_shot(X, labs, ncond);
end
r = mean(vals,'omitnan');

    function rv = one_shot(X, labs, ncond)
        % stratified split by label
        trA = false(size(labs)); trB = trA;
        for c = 1:ncond
            idx = find(labs==c);
            if numel(idx) < 2, continue; end
            idx = idx(randperm(numel(idx)));
            k = floor(numel(idx)/2);
            trA(idx(1:k))      = true;
            trB(idx(k+1:end))  = true;
        end
        if ~any(trA) || ~any(trB), rv = NaN; return; end

        % condition means for each half
        [BA, ~, mapA] = cond_means(X(trA,:), labs(trA), ncond);
        [BB, ~, mapB] = cond_means(X(trB,:), labs(trB), ncond);
        [~, ia, ib]   = intersect(mapA, mapB, 'stable');
        if isempty(ia), rv = NaN; return; end
        BA = BA(ia,:); BB = BB(ib,:);

        % center+scale by A, then correlate
        mu = mean(BA,1);
        sd = std(BA,0,1); sd(sd==0) = 1;
        BA0 = (BA - mu) ./ sd;
        BB0 = (BB - mu) ./ sd;

        rv = corr(BA0(:), BB0(:), 'type','Pearson','rows','complete');
    end
end

function q = map_level(lv, nb)
% lv in 1..5, nb is 3 or 5
if nb==5
    q = lv;                                % raw levels
elseif nb==3
    q = 1 + (lv>=3) + (lv>=4);             % your binfun
else
    error('NBins must be 3 or 5');
end
end



function [Xb, labsb, runb] = balance_by_label(X, labs, ncond, run_ids)
cnt = accumarray(labs,1,[ncond 1]);
tgt = max(2, floor(median(cnt(cnt>0))));
keep = false(size(labs));
for c = 1:ncond
    idx = find(labs==c);
    if numel(idx)>=2
        take = min(tgt, numel(idx));
        keep(idx(randperm(numel(idx), take))) = true;
    end
end
Xb    = X(keep,:);
labsb = labs(keep);
runb  = [];
if ~isempty(run_ids), runb = run_ids(keep); end
end



function acc = decode_attended_1D(data, labels, run_ids, kfolds)
% labels: integer class labels (e.g., 1..3 or 1..5)
folds = assign_folds(labels, kfolds, 2, run_ids);
accs  = nan(kfolds,1);
for f = 1:kfolds
    te = folds==f; tr = ~te;
    Xtr = data(tr,:); ytr = labels(tr);
    Xte = data(te,:); yte = labels(te);

    % z-score by train
    mu = mean(Xtr,1);
    sd = std(Xtr,[],1);
    sd(sd==0)=1;
    Xtr = (Xtr-mu)./sd;
    Xte = (Xte-mu)./sd;

    % learners over the classes present in TRAIN
    classes = unique(ytr);

    %     % SVM
    %     M = fitcecoc(Xtr, ytr, ...
    %         'Learners', templateLinear('Learner','svm','Lambda',1e-3), ...
    %         'ClassNames', classes);

    % logistic regression with l2 penalty as in Liang et al., 2025

    t = templateLinear( ...
        'Learner','logistic', ...
        'Regularization','ridge', ...
        'Lambda',1e-3, ...
        'Solver','lbfgs');
    %
    %     M = fitcecoc(Xtr, ytr, ...
    %         'Learners', t, ...
    %         'ClassNames', classes, ...
    %         'Coding','onevsall');

    M = fitcecoc(Xtr, ytr, 'Learners', t, ...
        'ClassNames', unique(ytr), ...
        'Coding','onevsone', ...
        'Prior','uniform');   % balanced classes


    yhat = predict(M, Xte);


    %     % balanced accuracy over TEST classes (use same order)
    %     C = confusionmat(yte, yhat, 'Order', classes);
    %     perClass = diag(C) ./ max(1,sum(C,2));
    %     accs(f) = mean(perClass,'omitnan');

    [C, order] = confusionmat(yte, yhat);  % order is the union
    testMask   = ismember(order, unique(yte));   % rows = test classes
    rows       = find(testMask);

    % balanced accuracy over rows (keep all columns!)
    perClass = zeros(numel(rows),1);
    for i = 1:numel(rows)
        r = rows(i);
        perClass(i) = C(r,r) / max(1, sum(C(r,:)));
    end
    accs(f) = mean(perClass,'omitnan');
end
acc = mean(accs,'omitnan');    % chance = 1/numel(unique(labels))
end



function acc = decode_multiclass(X, y, run_ids, kfolds, minPerClass)
% X: trials × features, y: integer class labels (1..K)
% run_ids can be [] ; minPerClass (e.g., 2) enforces basic class support

if nargin < 5, minPerClass = 2; end

% drop classes with too few reps
uc = unique(y(:))';
keepMask = false(size(y));
for c = uc
    idx = (y==c);
    if nnz(idx) >= minPerClass
        keepMask = keepMask | idx;
    end
end
X = X(keepMask,:); y = y(keepMask);
if numel(unique(y)) < 2 || size(X,1) < max(8, 2*kfolds)
    acc = NaN; return;
end
if ~isempty(run_ids), run_ids = run_ids(keepMask); end

folds = assign_folds(y, kfolds, 2, run_ids);
accs  = nan(kfolds,1);
for f = 1:kfolds
    te = folds==f; tr = ~te;
    Xtr = X(tr,:); ytr = y(tr);
    Xte = X(te,:); yte = y(te);


    % z-score by train
    mu = mean(Xtr,1); sd = std(Xtr,[],1); sd(sd==0)=1;
    Xtr = (Xtr - mu) ./ sd;  Xte = (Xte - mu) ./ sd;

    classes = unique(ytr);
    % svm

%     M = fitcecoc(Xtr, ytr, ...
%         'Learners', templateLinear('Learner','svm','Lambda',1e-3,'Solver','sgd'), ...
%         'ClassNames', classes);


    % logistic regression

    t = templateLinear('Learner','logistic', 'Regularization','ridge', ...
        'Lambda',1e-2, 'Solver','lbfgs');   % try 1e-2 or 1e-1

    M = fitcecoc(Xtr, ytr, 'Learners', t, ...
        'ClassNames', classes, ...
        'Coding','onevsone', ...
        'Prior','uniform');   % balanced classes

    yhat = predict(M, Xte);

    [C, order] = confusionmat(yte, yhat);  % order is the union
    testMask   = ismember(order, unique(yte));   % rows = test classes
    rows       = find(testMask);

    % balanced accuracy over rows (keep all columns!)
    perClass = zeros(numel(rows),1);
    for i = 1:numel(rows)
        r = rows(i);
        perClass(i) = C(r,r) / max(1, sum(C(r,:)));
    end
    accs(f) = mean(perClass,'omitnan');
end
acc = mean(accs,'omitnan');  % chance (fold-wise) ≈ mean(1/numel(unique(yte)))
end


