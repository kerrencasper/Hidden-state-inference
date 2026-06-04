function [T, nTrialsUsed] = summarize_dimres(res, subj_id, tw_tag)
% Summarize run_dimensionality_cvsvd results into a tidy table (one row per subset×model).

subj    = repmat({subj_id},0,1);
tw      = strings(0,1);
subset  = strings(0,1);
model   = strings(0,1);

khat        = [];
corrm       = [];
ntr_used    = [];
ncond_kept  = [];
rsh         = [];

% new metrics
nrmse_best  = [];   nrmse_khat = [];
ll_best_per_elem = [];  ll_khat = [];

% curves (cells)
kcurve_mean = {};   kcurve_sem = {};
ncurve_mean = {};   ncurve_sem = {};
llcurve_mean= {};   llcurve_sem= {};

% permutation placeholders
pcol = []; zcol = [];

% ---- decoding columns (new) ----
dec_att1D           = [];
dec_att1D_above     = [];
dec_unatt1D_1       = [];
dec_unatt1D_1_above = [];
dec_unatt1D_2       = [];
dec_unatt1D_2_above = [];

dec_axis1        = [];
dec_axis1_above  = [];
dec_axis2        = [];
dec_axis2_above  = [];
dec_att2D        = [];
dec_att2D_above  = [];

% optional null containers (kept as in your version)
hasNull = false;
null_nrmse_best       = [];
null_nrmse_khat       = [];
null_ll_best_per_elem = [];
null_ll_khat          = [];
null_nrmse_curve_mean = {};  null_nrmse_curve_sem = {};
null_ll_curve_mean    = {};  null_ll_curve_sem    = {};

for s = 1:numel(res)
    if isempty(res(s).models), continue; end

    % Pull decoding once per subset (defaults to NaN if absent)
    d = struct('att1D_acc',NaN,'att1D_aboveCh',NaN, ...
               'axis1_acc',NaN,'axis1_aboveCh',NaN, ...
               'unatt_1D_acc_1',NaN,'unatt_1D_aboveCh_1',NaN, ...
               'unatt_1D_acc_2',NaN,'unatt_1D_aboveCh_2',NaN, ...
               'axis2_acc',NaN,'axis2_aboveCh',NaN, ...
               'twod_acc',NaN,'twod_aboveCh',NaN);
    if isfield(res(s),'decoding') && ~isempty(res(s).decoding)
        fn = fieldnames(d);
        for k = 1:numel(fn)
            if isfield(res(s).decoding, fn{k}) && ~isempty(res(s).decoding.(fn{k}))
                d.(fn{k}) = res(s).decoding.(fn{k});
            end
        end
    end

    for m = 1:numel(res(s).models)
        M = res(s).models(m);
        if ~isfield(M,'name') || isempty(M.name), continue; end
        if ~isfield(M,'corr') || ~isfinite(M.corr), continue; end

        subj(end+1,1)     = {subj_id}; %#ok<AGROW>
        tw(end+1,1)       = string(tw_tag); %#ok<AGROW>
        subset(end+1,1)   = string(res(s).name); %#ok<AGROW>
        model(end+1,1)    = string(M.name); %#ok<AGROW>

        khat(end+1,1)       = getfd(M,'khat',NaN);                %#ok<AGROW>
        corrm(end+1,1)      = getfd(M,'corr',NaN);                %#ok<AGROW>
        ntr_used(end+1,1)   = getfd(M,'nTrialsUsed',NaN);         %#ok<AGROW>
        ncond_kept(end+1,1) = getfd(M,'nCondsKept',NaN);          %#ok<AGROW>
        rsh(end+1,1)        = getfd(M,'splitHalfR',NaN);          %#ok<AGROW>

        kcurve_mean{end+1,1} = getfd(M,'kcurve_mean',[]);         %#ok<AGROW>
        kcurve_sem{end+1,1}  = getfd(M,'kcurve_sem',[]);          %#ok<AGROW>

        nrmse_best(end+1,1)  = getfd(M,'nrmse_best',NaN);         %#ok<AGROW>
        nrmse_khat(end+1,1)  = getfd(M,'nrmse_khat',NaN);         %#ok<AGROW>
        ncurve_mean{end+1,1} = getfd(M,'nrmse_curve_mean',[]);    %#ok<AGROW>
        ncurve_sem{end+1,1}  = getfd(M,'nrmse_curve_sem',[]);     %#ok<AGROW>

        ll_best_per_elem(end+1,1) = getfd(M,'ll_best_per_elem',NaN); %#ok<AGROW>
        ll_khat(end+1,1)          = getfd(M,'ll_khat',NaN);          %#ok<AGROW>
        llcurve_mean{end+1,1}     = getfd(M,'ll_curve_mean',[]);     %#ok<AGROW>
        llcurve_sem{end+1,1}      = getfd(M,'ll_curve_sem',[]);      %#ok<AGROW>

        pcol(end+1,1) = NaN; zcol(end+1,1) = NaN;                    %#ok<AGROW>

        % repeat decoding for each model row
        dec_att1D(end+1,1)       = d.att1D_acc;        %#ok<AGROW>
        dec_att1D_above(end+1,1) = d.att1D_aboveCh;    %#ok<AGROW>
        dec_unatt1D_1(end+1,1)       = d.unatt_1D_acc_1;        %#ok<AGROW>
        dec_unatt1D_1_above(end+1,1) = d.unatt_1D_aboveCh_1;    %#ok<AGROW>
        dec_unatt1D_2(end+1,1)       = d.unatt_1D_acc_2;        %#ok<AGROW>
        dec_unatt1D_2_above(end+1,1) = d.unatt_1D_aboveCh_2;    %#ok<AGROW>

        dec_axis1(end+1,1)       = d.axis1_acc;        %#ok<AGROW>
        dec_axis1_above(end+1,1) = d.axis1_aboveCh;    %#ok<AGROW>
        dec_axis2(end+1,1)       = d.axis2_acc;        %#ok<AGROW>
        dec_axis2_above(end+1,1) = d.axis2_aboveCh;    %#ok<AGROW>
        dec_att2D(end+1,1)       = d.twod_acc;         %#ok<AGROW>
        dec_att2D_above(end+1,1) = d.twod_aboveCh;     %#ok<AGROW>


        % optional null capture
        if any(isfield(M, {'null_nrmse_best','null_ll_best_per_elem'}))
            hasNull = true;
            null_nrmse_best(end+1,1)       = getfd(M,'null_nrmse_best',NaN);       %#ok<AGROW>
            null_nrmse_khat(end+1,1)       = getfd(M,'null_nrmse_khat',NaN);       %#ok<AGROW>
            null_ll_best_per_elem(end+1,1) = getfd(M,'null_ll_best_per_elem',NaN); %#ok<AGROW>
            null_ll_khat(end+1,1)          = getfd(M,'null_ll_khat',NaN);          %#ok<AGROW>
            null_nrmse_curve_mean{end+1,1} = getfd(M,'null_nrmse_curve_mean',[]);  %#ok<AGROW>
            null_nrmse_curve_sem{end+1,1}  = getfd(M,'null_nrmse_curve_sem',[]);   %#ok<AGROW>
            null_ll_curve_mean{end+1,1}    = getfd(M,'null_ll_curve_mean',[]);     %#ok<AGROW>
            null_ll_curve_sem{end+1,1}     = getfd(M,'null_ll_curve_sem',[]);      %#ok<AGROW>
        end
    end
end

% base table
T = table( string(subj), tw, subset, model, ...
           khat, corrm, ntr_used, ncond_kept, rsh, ...
           nrmse_best, nrmse_khat, ll_best_per_elem, ll_khat, ...
           pcol, zcol, ...
           kcurve_mean, kcurve_sem, ...
           ncurve_mean, ncurve_sem, ...
           llcurve_mean, llcurve_sem, ...
           dec_att1D, dec_att1D_above, dec_axis1, dec_axis1_above, dec_axis2, dec_axis2_above, dec_att2D, dec_att2D_above, dec_unatt1D_1,dec_unatt1D_1_above ,dec_unatt1D_2,dec_unatt1D_2_above, ...
    'VariableNames', {'subject','time_window','subset','model_name', ...
                      'khat','corr','nTrialsUsed','nCondsKept','splitHalfR', ...
                      'nrmse_best','nrmse_khat','ll_best_per_elem','ll_khat', ...
                      'p_perm','z_perm', ...
                      'kcurve_mean','kcurve_sem', ...
                      'nrmse_curve_mean','nrmse_curve_sem', ...
                      'll_curve_mean','ll_curve_sem', ...
                      'dec_att1D','dec_att1D_aboveCh', ...
                      'dec_axis1','dec_axis1_aboveCh', ...
                      'dec_axis2','dec_axis2_aboveCh', ...
                      'dec_att2D','dec_att2D_above','dec_unatt1D_1','dec_unatt1D_1_above','dec_unatt1D_2','dec_unatt1D_2_above'});

% append nulls if present
if hasNull
    T.null_nrmse_best        = null_nrmse_best;
    T.null_nrmse_khat        = null_nrmse_khat;
    T.null_ll_best_per_elem  = null_ll_best_per_elem;
    T.null_ll_khat           = null_ll_khat;
    T.null_nrmse_curve_mean  = null_nrmse_curve_mean;
    T.null_nrmse_curve_sem   = null_nrmse_curve_sem;
    T.null_ll_curve_mean     = null_ll_curve_mean;
    T.null_ll_curve_sem      = null_ll_curve_sem;
end

% second output: vector aligned with table rows
nTrialsUsed = ntr_used;

end

function val = getfd(s, f, defaultVal)
if isstruct(s) && isfield(s,f) && ~isempty(s.(f))
    val = s.(f);
else
    val = defaultVal;
end
end
