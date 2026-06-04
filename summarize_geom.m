function [S, Trow] = summarize_geom(res, subj_id, contrast_name)

g = @(s,varargin) getfield_safe(s, varargin{:});

S = struct();
S.subject      = subj_id;
S.contrast     = contrast_name;

S.nFolds       = g(res,'nFolds',NaN);
S.nValidFolds  = g(res,'nValidFolds',NaN);

% ---- PS
S.PS_mean      = g(res,'PS','mean',NaN);
S.PS_sem       = g(res,'PS','sem',NaN);
S.PS_per_fold  = g(res,'PS','per_fold',[]);

% ---- RSA (fold means)
S.axisSep_mean = g(res,'RSA','axisSep_mean',NaN);
S.ortho_mean   = g(res,'RSA','ortho_mean',NaN);
S.parTL_mean   = g(res,'RSA','parTL_mean',NaN);
S.parTR_mean   = g(res,'RSA','parTR_mean',NaN);
S.parBest_mean = g(res,'RSA','parBest_mean',NaN);

% ---- RSA per-fold betas / permutation p
S.betas_TL_per_fold = g(res,'RSA_TL','per_fold',[]);
S.betas_TR_per_fold = g(res,'RSA_TR','per_fold',[]);
S.p_TL_per_fold     = g(res,'RSA_TL','pvals_per_fold',[]);
S.p_TL_mean         = g(res,'RSA_TL','pvals_mean',[]);
S.p_TR_per_fold     = g(res,'RSA_TR','pvals_per_fold',[]);
S.p_TR_mean         = g(res,'RSA_TR','pvals_mean',[]);

% ---- Single-predictor sanity (optional)
S.single_r_TL_per_fold = g(res,'single','TL','r_per_fold',[]);
S.single_r_TR_per_fold = g(res,'single','TR','r_per_fold',[]);

if ~isempty(S.single_r_TL_per_fold)
    S.r_TL_mean = nanmean(S.single_r_TL_per_fold,1);
else
    S.r_TL_mean = [NaN NaN NaN];
end

if ~isempty(S.single_r_TR_per_fold)
    S.r_TR_mean = nanmean(S.single_r_TR_per_fold,1);
else
    S.r_TR_mean = [NaN NaN NaN];
end


% ---- MDS snapshots (prefer coords_raw if present, fallback to coords)
S.MDS_coords_raw   = g(res,'MDS','coords_raw', g(res,'MDS','coords',[]));
S.MDS_coords_model = g(res,'MDS','coords_model',[]);
S.MDS_congruence   = g(res,'MDS','congruence',[]);
S.MDS_coords_pca   = g(res,'MDS','coords_pca',[]);
S.MDS_template     = g(res,'MDS','template',[]);
S.MDS_labels       = g(res,'MDS','labels',[]);
S.MDS_whichset     = g(res,'MDS','whichset',[]);
S.MDS_evals        = g(res,'MDS','evals',[]);


% ---- NEW: subject-level neural RDM (already min–max rescaled to [0,1])
S.RDM_neural01 = g(res,'RDM','neural_01',[]);
S.RDM_neural01_z = g(res,'RDM','neural_01_z',[]);
S.RDM_neural01_norm = g(res,'RDM','neural_01_norm',[]);
S.RDM_nLevels  = g(res,'RDM','nLevels',NaN);
S.RDM_labels   = g(res,'RDM','labels',[]);
S.RDM_whichset = g(res,'RDM','whichset',[]);

% convenient vector form (upper triangle) if present
if ~isempty(S.RDM_neural01)
    S.RDM_vec = squareform(S.RDM_neural01,'tovector');
else
    S.RDM_vec = [];
end

% ---- tidy one-row table for group stats
Trow = table( string(subj_id), string(contrast_name), ...
    S.nFolds, S.nValidFolds, ...
    S.PS_mean, S.PS_sem, ...
    S.axisSep_mean, S.ortho_mean, S.parTL_mean, S.parTR_mean, S.parBest_mean, ...
    'VariableNames', {'subject','contrast','nFolds','nValidFolds', ...
                      'PS_mean','PS_sem','AxisSep','Ortho','ParTL','ParTR','ParBest'});
end


% ================= helpers =================
function v = getfield_safe(s, varargin)
% Safe nested field access with default fallback at the end argument.
% Usage: getfield_safe(S, 'A','B','C', default)
% If any field is missing, returns default.

    if isempty(varargin)
        v = s; return
    end
    % last arg is default
    def = varargin{end};
    path = varargin(1:end-1);

    cur = s;
    for i = 1:numel(path)
        f = path{i};
        if ~(isstruct(cur) && isfield(cur, f))
            v = def; return
        end
        cur = cur.(f);
    end
    v = cur;
end
