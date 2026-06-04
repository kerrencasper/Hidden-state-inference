function results = run_parallelism_rsa(data, varargin)
% Geometry analysis: Parallelism Score (PS) + cross-validated RSA
% Works with 1D / 2D / ALL trials, early/late gating, attended-axis logic,
% and 3- vs 5-level axes.
%
% Expects trialinfo fields:
%   .trial_nu_within_char  (int; for early/late gating)
%   .dimensions            (1 or 2)
%   .first_stim_identity / .sec_stim_identity : 1x3 vector [x y z] in 1..5
%   .digits                : e.g., {2,'a'} or {3,'b',1,'a'} (for AttendedSource='digits')
%
% Usage (example):
% res = run_parallelism_rsa(data, ...
%    'TimeWindow',[3 3.5], 'WhichTrials','2D', ...
%    'EarlyTrialsMax',[], 'LateTrialsMin',1,'LateTrialsMax',2, ...
%    'UseAllLevels',true, 'AttendedSource','digits', 'StrictAttention',true, ...
%    'KFolds',4, 'RunIDField','context_id', 'MinTrialsPerLoc',2, ...
%    'Permutations',1000, 'Verbose',true);

p = inputParser;
addParameter(p,'TimeWindow',[3 3.5],@(x)isnumeric(x)&&numel(x)==2);
addParameter(p,'WhichTrials','ALL',@(s)any(strcmpi(s,{'ALL','1D','2D'})));
addParameter(p,'EarlyTrialsMax',[],@(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMin',[], @(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'LateTrialsMax',[], @(x) isempty(x) || (isscalar(x)&&isnumeric(x)));
addParameter(p,'UseAllLevels',false,@islogical);               % true -> 1..5 ; false -> {1,2,4,5}
addParameter(p,'AttendedSource','canonical',@(s)any(strcmpi(s,{'canonical','digits'})));
addParameter(p,'StrictAttention',false,@islogical);
addParameter(p,'KFolds',4,@(x)isnumeric(x)&&isscalar(x)&&x>=2);
addParameter(p,'RunIDField','',@(s)ischar(s)||isstring(s));
addParameter(p,'MinTrialsPerLoc',2,@(x)isnumeric(x)&&isscalar(x)&&x>=1);
addParameter(p,'Permutations',1000,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'Verbose',true,@islogical);
parse(p,varargin{:});
opt = p.Results;

% ----- choose stim identity field based on time window
stim2_onset = 2.5;
if opt.TimeWindow(2) <= stim2_onset
    stim_field = 'first_stim_identity';
elseif opt.TimeWindow(1) >= stim2_onset
    stim_field = 'sec_stim_identity';
else
    % if window straddles, pick the majority; default to second-stim late window
    stim_field = 'sec_stim_identity';
end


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

% ----- time selection
ti = nearest(data.time,opt.TimeWindow(1)):nearest(data.time,opt.TimeWindow(2));
if isempty(ti), error('TimeWindow has no samples in data.time.'); end

trlinfo = cell2mat(data.trialinfo);

% Early/late gating
trl_nu = [trlinfo.trial_nu_within_char];
sel = true(size(trl_nu));
if ~isempty(opt.EarlyTrialsMax), sel = sel & (trl_nu <= opt.EarlyTrialsMax); end
if ~isempty(opt.LateTrialsMin),  sel = sel & (trl_nu >= opt.LateTrialsMin);  end
if ~isempty(opt.LateTrialsMax),  sel = sel & (trl_nu <= opt.LateTrialsMax);  end

% 1D / 2D / ALL selection
dims = [trlinfo.dimensions];
switch lower(opt.WhichTrials)
    case '1d',  sel = sel & (dims==1);
    case '2d',  sel = sel & (dims==2);
    case 'all', % keep as is
end
idx_keep = find(sel);
if isempty(idx_keep)
    error('No trials after early/late and WhichTrials filtering.');
end

% Trial × features matrix
Xall = squeeze(mean(data.trial(:, :, ti), 3));
X    = Xall(idx_keep, :);

% ---------------------------------------------------------------
% Extract attended vs unattended levels for each trial
% ---------------------------------------------------------------

ntr = numel(idx_keep);
att_axes = zeros(ntr,2); % [att1, att2]; (0 if N/A)
att_levels_1  = nan(ntr,1);   % level on attended axis
att_levels_2 = nan(ntr,1);   % first unattended axis

% Get the level triplet for each trial (x,y,z)
allLevels = [trlinfo.(stim_field)];
if ~iscell(allLevels)
    allLevels = num2cell(allLevels, 1);
end

for ii = 1:ntr
    % 1) attended axis/axes from digits
    dcell = data.trialinfo{idx_keep(ii)}.digits;
    nums  = dcell(cellfun(@isnumeric, dcell));
    if numel(nums) >= 1
        att_axes(ii,1) = nums{1};
    end
    if numel(nums) >= 2
        att_axes(ii,2) = nums{2};
    end

    % 2) levels [x y z] for this trial
    lv = data.trialinfo{idx_keep(ii)}.(stim_field);
    if ~iscell(lv), lv = {lv}; end
    lv = lv{1}; % [x y z]

    if numel(lv)==3 && all(isfinite(lv))
        att_dim = att_axes(ii,1);
        if att_dim>=1 && att_dim<=3
            att_levels_1(ii) = lv(att_axes(ii,1));
           
            att_levels_2(ii) = lv(att_axes(ii,2));
           
        end
    end
end


% Levels to use (five vs non-centre four)
if opt.UseAllLevels
    useLevels = 1:5;      pos = [-2 -1 0 1 2];
else
    useLevels = [1 2 4 5]; pos = [-2 -1 1 2];
end

% Run IDs (optional)
run_ids = [];
if ~isempty(opt.RunIDField) && isfield(trlinfo,opt.RunIDField)
    tmp = {trlinfo.(opt.RunIDField)}; if iscell(tmp), tmp = cell2mat(tmp); end
    run_ids = tmp(idx_keep);
end

% ==========================
% Folds (stratify on joint labels actually used)
% ==========================

% ---------------------------------------------------------------
% Create folds separately for attended and each unattended axis
% ---------------------------------------------------------------
folds_att     = assign_folds(nansafe(att_levels_1),   opt.KFolds, 2, run_ids);
folds_unatt_1 = assign_folds(nansafe(att_levels_2),  opt.KFolds, 2, run_ids);


% ---------------------------------------------------------------
% Run geometry analysis separately for each unattended dimension
% ---------------------------------------------------------------

K = opt.KFolds;
PS_vals  = nan(K,1);
betas_TL = nan(K,3);   % [AxisSep, Ortho, Parallel_TL]
betas_TR = nan(K,3);   % [AxisSep, Ortho, Parallel_TR]
pvals_TL = nan(K,3);
pvals_TR = nan(K,3);

for f = 1:K
    te_att  = (folds_att    == f);
    te_unatt = (folds_unatt_1  == f);
    te = te_att | te_unatt;    % include all trials from both axes’ held-out folds

    % Condition means for attended and unattended axes
    [Mx, Lx] = means_for_axis(X(te,:), att_levels_1(te),  useLevels, opt.MinTrialsPerLoc);
    [My, Ly] = means_for_axis(X(te,:), att_levels_2(te),  useLevels, opt.MinTrialsPerLoc);

    % Keep only the intersection of levels so pairs align
    common = intersect(Lx, Ly);
    if numel(common) < 3
        if opt.Verbose, fprintf('Fold %d: not enough common levels; skipping.\n', f); end
        continue
    end
    Mx = reorder_to(Mx, Lx, common);
    My = reorder_to(My, Ly, common);

    % ----- Parallelism Score -----
    PS_vals(f) = parallelism_score(Mx, My);

    % ----- Neural RDM -----
    Zp = [Mx; My];                           % nCommon*2 patterns
    R_neural = pdist(Zp, 'cosine');

    if ~exist('Rneural_sq','var') || isempty(Rneural_sq)
        Rneural_sq = cell(opt.KFolds,1);
    end
    Rneural_sq{f} = squareform(R_neural);   % store full square RDM for this fold


    % ----- Model RDMs -----
    nL = size(Mx,1);
    R_axissep = axis_separation_rdm(nL, nL);
    pc = map_levels_to_pos(common, opt.UseAllLevels);
    pc = pc(:); % make sure vector (should be)

    coords_ortho = [ [pc, zeros(nL,1)]; [zeros(nL,1), pc] ];
    coords_TL    = [ [ pc, zeros(nL,1) ]; [ -pc,  ones(nL,1) ] ];
    coords_TR    = [ [ pc, zeros(nL,1) ]; [  pc,  ones(nL,1) ] ];

    R_ortho  = pdist(coords_ortho, 'euclidean');
    R_par_TL = pdist(coords_TL,  'euclidean');
    R_par_TR = pdist(coords_TR,  'euclidean');

    % ----- Regression (RSA) -----
    y    = zscore(R_neural(:));
    ZmTL = zscore_cols([R_axissep(:), R_ortho(:), R_par_TL(:)]);
    ZmTR = zscore_cols([R_axissep(:), R_ortho(:), R_par_TR(:)]);
    betas_TL(f,:) = ZmTL \ y;
    betas_TR(f,:) = ZmTR \ y;

    % (Note: Axis separation sign flipped for consistency with Zhang et al.
    % 2025) (did pdist, whereas they do the opposite)
    betas_TL(:,1) = -betas_TL(:,1);
    betas_TR(:,1) = -betas_TR(:,1);


    % --- Single-predictor correlations (per fold) ---
    r_axisSep = corr(zscore(R_neural(:)), zscore(R_axissep(:)), 'rows','complete');
    r_ortho   = corr(zscore(R_neural(:)), zscore(R_ortho(:)),   'rows','complete');
    r_parTL   = corr(zscore(R_neural(:)), zscore(R_par_TL(:)),  'rows','complete');
    r_parTR   = corr(zscore(R_neural(:)), zscore(R_par_TR(:)),  'rows','complete');

    % store per-fold
    if ~exist('r_single_TL','var')
        r_single_TL = nan(K,3);   % [AxisSep, Ortho, Parallel_TL]
        r_single_TR = nan(K,3);   % [AxisSep, Ortho, Parallel_TR]
    end
    r_single_TL(f,:) = [r_axisSep, r_ortho, r_parTL];
    r_single_TR(f,:) = [r_axisSep, r_ortho, r_parTR];




    % ----- Permutation test -----
    if opt.Permutations > 0
        null_TL = nan(opt.Permutations,3);
        null_TR = nan(opt.Permutations,3);
        for pidx = 1:opt.Permutations
            perm  = randperm(2*nL);
            Dperm = pdist(Zp(perm,:), 'cosine');
            yperm = zscore(Dperm(:));
            null_TL(pidx,:) = ZmTL \ yperm;

            perm  = randperm(2*nL);
            Dperm = pdist(Zp(perm,:), 'cosine');
            yperm = zscore(Dperm(:));
            null_TR(pidx,:) = ZmTR \ yperm;
        end
        pvals_TL(f,:) = two_sided_p(betas_TL(f,:), null_TL);
        pvals_TR(f,:) = two_sided_p(betas_TR(f,:), null_TR);
    end

% --- Permutation p-values for single-predictor correlations (per fold) ---
    if opt.Permutations > 0
    rnull_TL = nan(opt.Permutations,3);  % [AxisSep, Ortho, Parallel_TL]
    rnull_TR = nan(opt.Permutations,3);  % [AxisSep, Ortho, Parallel_TR]
    for pidx = 1:opt.Permutations
        perm  = randperm(2*nL);
        Dperm = pdist(Zp(perm,:), 'cosine');
        yperm = zscore(Dperm(:));

        rnull_TL(pidx,1) = corr(yperm, zscore(R_axissep(:)), 'rows','complete');
        rnull_TL(pidx,2) = corr(yperm, zscore(R_ortho(:)),   'rows','complete');
        rnull_TL(pidx,3) = corr(yperm, zscore(R_par_TL(:)),  'rows','complete');

        rnull_TR(pidx,1) = corr(yperm, zscore(R_axissep(:)), 'rows','complete');
        rnull_TR(pidx,2) = corr(yperm, zscore(R_ortho(:)),   'rows','complete');
        rnull_TR(pidx,3) = corr(yperm, zscore(R_par_TR(:)),  'rows','complete');
    end

    if ~exist('p_single_TL','var'), p_single_TL = nan(K,3); end
    if ~exist('p_single_TR','var'), p_single_TR = nan(K,3); end

    % two-sided p
    p_single_TL(f,:) = [ ...
        mean(abs(rnull_TL(:,1)) >= abs(r_axisSep)), ...
        mean(abs(rnull_TL(:,2)) >= abs(r_ortho)),   ...
        mean(abs(rnull_TL(:,3)) >= abs(r_parTL))    ...
    ];

    p_single_TR(f,:) = [ ...
        mean(abs(rnull_TR(:,1)) >= abs(r_axisSep)), ...
        mean(abs(rnull_TR(:,2)) >= abs(r_ortho)),   ...
        mean(abs(rnull_TR(:,3)) >= abs(r_parTR))    ...
    ];
    end

end

% RDMs
D_par_TL    = squareform(pdist(coords_TL,   'euclidean'));
D_par_TR    = squareform(pdist(coords_TR,   'euclidean'));
D_ortho     = squareform(pdist(coords_ortho,'euclidean'));


par_best = nan(K,1);
for f = 1:K
    if isnan(PS_vals(f)), continue; end
    if PS_vals(f) >= 0
        par_best(f) = betas_TL(f,3);
    else
        par_best(f) = betas_TR(f,3);
    end
end

valid_folds = ~isnan(PS_vals);

% If you also want to require valid betas:
% valid_folds = valid_folds & all(isfinite(betas_TL),2) & all(isfinite(betas_TR),2);

% Helper for SEM
sem = @(v) std(v,'omitnan') / sqrt(sum(isfinite(v)));

% Choose a stable name for this contrast:
outname = 'att_1_vs_att_2';   % <- change to 'att_vs_unatt2' or loop externally if needed

% Top-level
results.(outname).nFolds       = K;
results.(outname).nValidFolds  = sum(valid_folds);

% PS
results.(outname).PS.mean      = mean(PS_vals, 'omitnan');
results.(outname).PS.sem       = sem(PS_vals);
results.(outname).PS.per_fold  = PS_vals;

% RSA (means across folds)
results.(outname).RSA.axisSep_mean = mean(betas_TL(:,1), 'omitnan');  % same column in TR
results.(outname).RSA.ortho_mean   = mean(betas_TL(:,2), 'omitnan');
results.(outname).RSA.parTL_mean   = mean(betas_TL(:,3), 'omitnan');
results.(outname).RSA.parTR_mean   = mean(betas_TR(:,3), 'omitnan');
results.(outname).RSA.parBest_mean = mean(par_best,       'omitnan');
results.(outname).RSA.RDM_orthogonal = D_ortho;
results.(outname).RSA.RDM_TL         = D_par_TL;
results.(outname).RSA.RDM_TR         = D_par_TR;

% ---------- summarize neural RDM across folds (mean of available folds) ----------
validR = ~cellfun(@isempty, Rneural_sq);
if any(validR)
    Rstack = cat(3, Rneural_sq{validR});
    Rmean  = mean(Rstack, 3, 'omitnan');

    % min–max rescale to [0,1] within subject, as in the paper
    lo = min(Rmean(:)); hi = max(Rmean(:));
    if hi > lo
        Rmean01 = (Rmean - lo) / (hi - lo);
    else
        Rmean01 = Rmean;  % degenerate case
    end

    R = Rmean;                             % your square RDM (n × n)
    n = size(R,1);
    mask = ~eye(n);                        % logical mask for off-diagonal entries

    vals = R(mask);                        % vector of off-diagonal dissimilarities
    vals_z = zscore(vals);                 % standardize

    Rz = zeros(size(R));
    Rz(mask) = vals_z;                     % put z-scored values back
    Rz(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero

    RmeanNorm = Rmean / mean(Rmean(:),'omitnan');

    results.(outname).RDM.neural_01 = Rmean01;  % square, size = 2*nL_all
    results.(outname).RDM.neural_01_z = Rz;  % square, size = 2*nL_all
    results.(outname).RDM.neural_01_norm = RmeanNorm;  % square, size = 2*nL_all
    results.(outname).RDM.nLevels   = size(Rmean01,1);
  
end

% RSA (per-fold, keep everything so you can do across-subject stats later)
results.(outname).RSA_TL.per_fold  = betas_TL;   % [K x 3] -> [AxisSep, Ortho, Parallel_TL]
results.(outname).RSA_TR.per_fold  = betas_TR;   % [K x 3] -> [AxisSep, Ortho, Parallel_TR]

% If you computed permutation p-values, save them too (guard if not created)
if exist('pvals_TL','var') && ~isempty(pvals_TL)
    results.(outname).RSA_TL.pvals_per_fold = pvals_TL;   % [K x 3]
    results.(outname).RSA_TL.pvals_mean     = mean(pvals_TL, 'omitnan');
end
if exist('pvals_TR','var') && ~isempty(pvals_TR)
    results.(outname).RSA_TR.pvals_per_fold = pvals_TR;   % [K x 3]
    results.(outname).RSA_TR.pvals_mean     = mean(pvals_TR, 'omitnan');
end

% Nice one-line summary
if opt.Verbose
    fprintf('%s: PS=%.3f | AxisSep=%.3f | Ortho=%.3f | ParTL=%.3f | ParTR=%.3f | ParBest=%.3f | valid folds=%d/%d\n', ...
        outname, ...
        results.(outname).PS.mean, ...
        results.(outname).RSA.axisSep_mean, ...
        results.(outname).RSA.ortho_mean, ...
        results.(outname).RSA.parTL_mean, ...
        results.(outname).RSA.parTR_mean, ...
        results.(outname).RSA.parBest_mean, ...
        results.(outname).nValidFolds, results.(outname).nFolds);
end

% ---------------- MDS snapshot on all trials (visualization only) ----------------
[MA_all, LA_all] = means_for_axis(X, att_levels_1, useLevels, opt.MinTrialsPerLoc);
[MB_all, LB_all] = means_for_axis(X, att_levels_2, useLevels, opt.MinTrialsPerLoc);

common_all = intersect(LA_all, LB_all);


MA_all = reorder_to(MA_all, LA_all, common_all);
MB_all = reorder_to(MB_all, LB_all, common_all);
nL_all = size(MA_all,1);

Z_all = [MA_all; MB_all];                  % (2*nL_all) × F
D_all = squareform(pdist(Z_all, 'cosine'));
[Y2, evals] = cmdscale(D_all, 2);          % 2D embedding

% ----- Build an orthogonal template in the SAME point order -----
pc = map_levels_to_pos(common_all, opt.UseAllLevels);        % e.g. [-2 -1 1 2]' or [-2 -1 0 1 2]'
Tcoords = [ [pc, zeros(nL_all,1)]; [zeros(nL_all,1), pc] ];  % [att1; att2]

% ----- Procrustes-align subject MDS to template (normalizes pose+scale) -----
[congruence_procrust, Y_model] = procrustes(Tcoords, Y2, 'Scaling', true, 'Reflection', true);


% Save coords + labels
results.(outname).MDS.coords_raw   = Y2;        % (2*nL)×2
results.(outname).MDS.coords_model = Y_model;   % model-aligned coordinates
results.(outname).MDS.congruence   = congruence_procrust;   % model-aligned coordinates
results.(outname).MDS.template     = Tcoords;   % (for plotting reference grid)
results.(outname).MDS.labels       = [common_all(:); common_all(:)];
results.(outname).MDS.whichset     = [ones(nL_all,1); 2*ones(nL_all,1)];
results.(outname).MDS.evals        = evals;

% Optional quick plot:
if opt.Verbose
    figure('Name',[outname ' MDS']);
    hold on
    a1 = Y2(1:nL_all,:);
    a2 = Y2(nL_all+1:end,:);
    plot(a1(:,1), a1(:,2), '-o', 'Color',[0 0.45 0.74], 'LineWidth',1.5);
    plot(a2(:,1), a2(:,2), '-s', 'Color',[0.85 0.33 0.10], 'LineWidth',1.5);
    text(a1(:,1), a1(:,2), string(common_all), 'VerticalAlignment','bottom', 'HorizontalAlignment','left');
    text(a2(:,1), a2(:,2), string(common_all), 'VerticalAlignment','top', 'HorizontalAlignment','right');
    axis equal; axis tight; grid on;
    xlabel('MDS Dim 1'); ylabel('MDS Dim 2');
    title([outname ' — 2D neural geometry']);
    legend({'att1','att2'}, 'Location','best'); hold off
end


end


% ====================== Helpers ======================

function [M, keptLevels] = means_for_axis(X, labels, useLevels, minReps)
M = nan(numel(useLevels), size(X,2));
kept = false(numel(useLevels),1);
for i = 1:numel(useLevels)
    idx = labels==useLevels(i);
    if nnz(idx) >= minReps
        M(i,:) = mean(X(idx,:),1);
        kept(i)= true;
    end
end
M = M(kept,:);
keptLevels = useLevels(kept);
end

function M2 = reorder_to(M, haveLevels, wantLevels)
[~, ia] = ismember(wantLevels, haveLevels);
M2 = M(ia,:);
end

function ps = parallelism_score(Mx, My)
% Average cosine similarity between all pairwise coding directions
n = size(Mx,1);
pairs = nchoosek(1:n,2);
cs = nan(size(pairs,1),1);
for k = 1:size(pairs,1)
    i = pairs(k,1); j = pairs(k,2);
    dx = Mx(j,:) - Mx(i,:);
    dy = My(j,:) - My(i,:);
    
    na = norm(dx); 
    nb = norm(dy);

    if na==0 || nb==0
        c = NaN; 
    else
        c = (dx*dy')/(na*nb); 
    end
    cs(k) = c;
end
ps = mean(cs,'omitnan');  % ∈ [-1,1]
end

function c = cos_sim(a,b)
na = norm(a); 
nb = norm(b);
if na==0 || nb==0, c = NaN; else, c = (a*b')/(na*nb); end
end

function v = nansafe(v)
v(~isfinite(v)) = -99999;
end

function R = axis_separation_rdm(nx, ny)
n = nx+ny;
Rmat = zeros(n);
Rmat(1:nx, nx+1:end) = 1;
Rmat(nx+1:end, 1:nx) = 1;
R = squareform(Rmat,'tovector');
end

function Z = zscore_cols(M)
Z = M;
for j = 1:size(M,2)
    col = M(:,j);
    s = std(col); if ~isfinite(s) || s==0, s = 1; end
    Z(:,j) = (col - mean(col))./s;
end
end

function p = two_sided_p(b_obs, Bnull)
p = nan(size(b_obs));
for j = 1:numel(b_obs)
    bj = b_obs(j); bn = Bnull(:,j);
    p(j) = mean(abs(bn) >= abs(bj));
end
end

function pos = map_levels_to_pos(levels, useAll)
if useAll
    % map 1..5 -> [-2 -1 0 1 2], but only return for requested levels
    look = containers.Map(num2cell(1:5), num2cell([-2 -1 0 1 2]));
else
    % map {1,2,4,5} -> [-2 -1 1 2]
    look = containers.Map({1,2,4,5}, {-2,-1,1,2});
end
pos = zeros(numel(levels),1);
for i = 1:numel(levels)
    pos(i) = look(levels(i));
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
