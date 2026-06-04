function plot_SVD_model_scores(res, title_tag)
    mdl_order = {'1D','2D','3D'};  % display order
    cmap = lines(3);
    figure('Color','w'); tiledlayout(1,numel(res),'Padding','compact','TileSpacing','compact');
    for s = 1:numel(res)
        nexttile; hold on
        if isempty(res(s).models), title([res(s).name ' (no data)']); continue; end
        % pull means
        names = {res(s).models.name};
        ms = zeros(1,3); ks = zeros(1,3);
        for i = 1:3
            target = find(startsWith(names, mdl_order{i}), 1); % match '1D','2D','3D'
            if ~isempty(target)
                ms(i) = res(s).models(target).corr;
                ks(i) = res(s).models(target).khat;
            else
                ms(i) = NaN; ks(i)=NaN;
            end
        end
        b = bar(1:3, ms); b.FaceColor='flat'; for i=1:3, b.CData(i,:) = cmap(i,:); end
        set(gca,'XTick',1:3,'XTickLabel',mdl_order); ylabel('Mean max r'); ylim([0 max([ms,0.01])*1.2]);
        title(sprintf('%s\nn=%d', res(s).name, res(s).nTrials));
        % annotate k-hat
        for i=1:3
            if ~isnan(ms(i))
                text(i, ms(i)+0.01, sprintf('k=%.2f', ks(i)), 'HorizontalAlignment','center');
            end
        end
        hold off
    end
    sgtitle(['CV-SVD model scores — ' title_tag]);
end