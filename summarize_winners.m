function summarize_winners(data, results, varargin)
for s = 1:numel(results)
    if isempty(results(s).models), continue; end
    ms = results(s).models; [mx,ix] = max([ms.corr]);
    fprintf('\n== %s ==\n', results(s).name);
    for m = 1:numel(ms)
        if isempty(ms(m).name), continue; end
        fprintf('  %-6s r=%.3f  k=%.2f  n=%d\n', ms(m).name, ms(m).corr, ms(m).khat, ms(m).nTrialsUsed);
    end
    if isnan(mx), continue; end
    key = @(nm) nm(1:2);  % '3D','2D','1D'
    try
        [pval, r_emp] = permtest_cvsvd(data, results, 'subset', results(s).name, 'model', key(ms(ix).name), varargin{:});
        fprintf('  Winner: %s (r=%.3f). Perm p=%.4f vs label-shuffle.\n', ms(ix).name, r_emp, pval);
    catch
        fprintf('  Winner: %s (r=%.3f). (perm test skipped)\n', ms(ix).name, mx);
    end
end
end