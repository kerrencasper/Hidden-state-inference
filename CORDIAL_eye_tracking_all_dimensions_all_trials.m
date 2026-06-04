
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];

settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};


addpath(genpath('help_functions'))
load('colour_scheme.mat')

settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_2 = brewermap(10,'Oranges');

settings.phases_eye         = {'rev'};
settings.phases_beh         = {'serial reversal learning'};
settings.dim_dimensions     = {'wheels', 'rear wing', 'window'};
settings.time_to_incl       = [-1000 4000];

settings.to_load_serial_rev = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/MEG_experiment/output';
settings.relevant_columns = {'number_trial','sub','phase', 'dim_trained', 'reaction_time', 'response', 'correct_response',...
    'accuracy','trial_onset','reward_1','reward_2','reward_structure', 'prc_correct', 'stimulus_1_onset', 'stimulus_2_onset',...
    'which_first_stimulus', 'which_second_stimulus', 'show_switch'};


settings.dimensions = {[1,2],[1,3],[2,3]};

settings.plot = 0;

% accuracy
settings.accuracy  = 0; % 0 = all trials, 1 =  only correct trials

%----------------------------------------------------------------------
%----------------------------------------------------------------------
%---------------------------EYE TRACKING----------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------

addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/Analyse_results')
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/eye_tracking/edf-converter-master'))
addpath(genpath("/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/toolbox/Psychtoolbox"))


%----------------------------------------------------------------------
%                           Parameter settings
%----------------------------------------------------------------------

settings.twelveeighty   = 1;
settings.fieldtrip      = 1;

% resampling

settings.downsample = 1;
settings.ori_sr     = 1000;
settings.new_sr     = 250;



%----------------------------------------------------------------------
%                    Define areas of interest in which
%                  gaze need to fall within to be included
%----------------------------------------------------------------------


% create areas of interest

% rear wing

% x1 y1 x2 y2 (0, 0, 1280, 1024), starting from top left corner
if settings.twelveeighty == 1

    settings.rear_wing_polygon.x = [360, 480, 480, 450, 440, 420, 400, 380, 360, 360];
    settings.rear_wing_polygon.y = [340, 340, 425, 425, 520, 535, 520, 425, 425, 340];


    settings.window_rectangle.x = [470, 500, 530, 560, 590, 620, 650, 680, 710, 740, 770, 800, 830, 830, 470, 470];
    settings.window_rectangle.y = [490, 460, 440, 425, 410, 400, 395, 400, 410, 425, 440, 460, 490, 500, 500, 490];

    settings.wheel_back          = [385 540 500 690];
    settings.wheel_front         = [845 540 960 690];
else
    settings.rear_wing_rectangle = [670 360 770 540];
    settings.window_rectangle    = [790 420 1150 510];
    settings.wheel_back          = [710 570 820 720];
    settings.wheel_front         = [1165 570 1280 720];
end



%----------------------------------------------------------------------
%                            organise data
%----------------------------------------------------------------------

main_result     = cell(1,length(settings.subjects));

numWorkers = 4; %

parpool('local', numWorkers);


parfor isubject = 1:length(settings.subjects)

    isubject

    tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data_tmp = tmp.data_tmp;

    tmp = load([settings.data_dir, 'eye_data_', settings.subjects{isubject}]); % data at 250Hz
    data_eye = tmp.eye_info;

    fname = [settings.to_load_serial_rev,sprintf('/%02s/co_rev_%02s',settings.subjects{isubject},settings.subjects{isubject}),'.xlsx'];
    data_serial_rev  = readtable(fname);

    show_switch = data_serial_rev.show_switch;

    % Assuming show_switch is already in the workspace
    trial_nu_within_char = zeros(size(show_switch));  % Preallocate
    counter = 0;

    for t = 1:length(show_switch)
        if show_switch(t) == 1
            counter = 1;
        else
            counter = counter + 1;
        end
        trial_nu_within_char(t) = counter;
    end

    % Save into your data structure
    data_serial_rev.trial_nu_within_char = trial_nu_within_char;

    % add names of columns in trialinfo
    a = load('column_names.mat');
    column_names = a.column_names;

    num_trials = size(data_serial_rev,1);
    tmp = cell(size(data_serial_rev,1),1);
    % Loop through each entry (trial)
    for ientry = 1:num_trials
        % Initialize a new trialinfo structure for the current entry
        tmp{ientry,1} = struct();

        % Loop through each column name
        for icolumn = 1:numel(column_names)
            % Get the column name
            column_name = column_names{icolumn};

            % Preprocess column name to ensure it's a valid field name
            % Replace spaces with underscores
            column_name = strrep(column_name,' ', '');

            % Extract the corresponding column data
            column_data = data_serial_rev{ientry, icolumn};

            % Assign the column data to the trialinfo structure with the column name as the field name
            tmp{ientry,1}.(column_name) = column_data;
        end
    end



    data_tmp.trial = [];
    data_tmp.trialinfo = tmp;

    trialinfo = data_tmp.trialinfo;

    trlinfo = cell2mat(trialinfo);


    reward_structure = [trlinfo.reward_structure];
%     reward_structure = strsplit(reward_structure);
%     reward_structure(1) = [];

    for itrial = 1:numel(trialinfo)

        which_first_stimulus        = trialinfo{itrial}.which_first_stimulus{:};
        which_second_stimulus       = trialinfo{itrial}.which_second_stimulus{:};
        stimulus_numbers_first      = str2double(regexp(which_first_stimulus, '\d+', 'match'));
        stimulus_numbers_second     = str2double(regexp(which_second_stimulus, '\d+', 'match'));

        trialinfo{itrial}.first_stim_identity   = {stimulus_numbers_first};
        trialinfo{itrial}.sec_stim_identity     = {stimulus_numbers_second};

        digits = str2double(regexp(reward_structure{itrial}, '\d', 'match')); % Extract digits
        letters = regexp(reward_structure{itrial}, '[A-Za-z]', 'match'); % Extract letters

        if  numel(digits)<2
            trialinfo{itrial}.dimensions = 1;
            % Create a row cell array
            row_cell = {NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
            end
        elseif numel(digits) ==2
            trialinfo{itrial}.dimensions = 2;
            row_cell = {NaN, '', NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
                if numel(digits) >= 2
                    row_cell{3} = digits(2); % Assign the second digit
                end
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
                if numel(letters) >= 2
                    row_cell{4} = letters{2}; % Assign the second letter
                end
            end
        end
        trialinfo{itrial}.digits = row_cell;

    end

    data_tmp.trialinfo = trialinfo;

    trlinfo = cell2mat(data_tmp.trialinfo);


    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 1D %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    %% just take trials for 1D
    idx = [trlinfo.dimensions]==1;

    data = [];
    data.trialinfo = data_tmp.trialinfo(idx);

    data_eye_1 = data_eye(idx);

    trlinfo = cell2mat(data.trialinfo);

    nitems = size(data.trialinfo,1);




    %% plot one participants x and y positions

    % centre data to fixation cross

     data_to_plot = [];


    data_to_plot.fix_on = NaN(numel(data.trialinfo),40);
    data_to_plot.fix_off = NaN(numel(data.trialinfo),40);
    data_to_plot.fix_dur = NaN(numel(data.trialinfo),40);
    data_to_plot.fix_x = NaN(numel(data.trialinfo),40);
    data_to_plot.fix_y = NaN(numel(data.trialinfo),40);

    trial_lengths   = cellfun(@(x) length(x.posX), data_eye_1);
    max_len         = max(trial_lengths);

    n_trials = numel(data.trialinfo);
    data_to_plot.posX    = nan(n_trials, max_len);
    data_to_plot.posY    = nan(n_trials, max_len);


    for irow = 1:n_trials
        posX = data_eye_1{irow}.posX;
        posY = data_eye_1{irow}.posY;

        len = length(posX);
        data_to_plot.posX(irow, 1:len) = ceil(posX);
        data_to_plot.posY(irow, 1:len) = round(posY);

        data_to_plot.fix_on(irow, 1:length(data_eye_1{irow}.fixation_start)) = data_eye_1{irow}.fixation_start;
        data_to_plot.fix_off(irow, 1:length(data_eye_1{irow}.fixation_end)) = data_eye_1{irow}.fixation_end;
        data_to_plot.fix_dur(irow, 1:length(data_eye_1{irow}.fixation_dur)) = data_eye_1{irow}.fixation_dur;
        data_to_plot.fix_x(irow, 1:length(data_eye_1{irow}.fixation_posX)) = ceil(data_eye_1{irow}.fixation_posX);
        data_to_plot.fix_y(irow, 1:length(data_eye_1{irow}.fixation_posY)) = ceil(data_eye_1{irow}.fixation_posY);
    end


    % interpolate nans using linear interpolation
    data_to_plot.posX = interpolate_data(data_to_plot.posX);
    data_to_plot.posY = interpolate_data(data_to_plot.posY);


    % restrict to -.5 to reaction time (after button press, feedback is
    % shown)

    RT = [trlinfo.reaction_time];
    TOI = linspace(-1,4,size(data_to_plot.posX,2));


    idx_time = NaN(size(RT,2),size(TOI,2));
    for irow = 1:size(RT,2)
        idx_time(irow,:)                = TOI < str2double(RT{irow})+2.5; % add 2.5 because it is after second cue onset
    end

    data_to_plot.posX(~idx_time) = NaN;
    data_to_plot.posY(~idx_time) = NaN;


    % restrict to time window for fixation

    idx_time = data_to_plot.fix_on > -1;

    data_to_plot.fix_x(~idx_time) = NaN;
    data_to_plot.fix_y(~idx_time) = NaN;


    % Take out out of bounds points for gaze and fixation
    data_to_plot.posX(data_to_plot.posX > 1280) = NaN;
    data_to_plot.posY(data_to_plot.posY > 1024) = NaN;

    data_to_plot.posX(data_to_plot.posX <= 0) = NaN;
    data_to_plot.posY(data_to_plot.posY <= 0) = NaN;

    data_to_plot.fix_x(data_to_plot.fix_x > 1280) = NaN;
    data_to_plot.fix_y(data_to_plot.fix_y > 1024) = NaN;

    data_to_plot.fix_x(data_to_plot.fix_x <= 0) = NaN;
    data_to_plot.fix_y(data_to_plot.fix_y <= 0) = NaN;


    attend_dim = [trlinfo.digits];
    attend_dim = attend_dim{1,1};

    if attend_dim == 1 % wheels


        shift_y = 10;  % vertical offset to match visuals

        % Rear wheel (circle)
        x1          = settings.wheel_back(1) + 25;
        x2          = settings.wheel_back(3) + 25;
        y1          = settings.wheel_back(2);
        y2          = settings.wheel_back(4);
        cx_back     = (x1 + x2) / 2;
        cy_back     = (y1 + y2) / 2 + shift_y;
        r_back      = 1.3 * min((x2 - x1), (y2 - y1)) / 2;  % 30% larger

        % Front wheel (circle)
        x1_1        = settings.wheel_front(1) - 25;
        x2_1        = settings.wheel_front(3) - 25;
        y1_1        = settings.wheel_front(2);
        y2_1        = settings.wheel_front(4);
        cx_front    = (x1_1 + x2_1) / 2;
        cy_front    = (y1_1 + y2_1) / 2 + shift_y;
        r_front     = 1.3 * min((x2_1 - x1_1), (y2_1 - y1_1)) / 2;  % 30% larger


    elseif attend_dim == 2 % rear wing


        x_1 = settings.rear_wing_polygon.x;
        y_1 = settings.rear_wing_polygon.y;



    elseif attend_dim == 3 % windows


        x_1 = settings.window_rectangle.x;
        y_1 = settings.window_rectangle.y;


    end


    % Calculate width and height of the rectangle


    if settings.plot == 1



        matrix_to_plot = data_to_plot;
        hheatmap = zeros(data_eye{1}.coordinates.wRect(3), data_eye{1}.coordinates.wRect(4),size(matrix_to_plot.posX,2));
        for irow = 1:size(matrix_to_plot.posX,1)

            for itime = 1:size(matrix_to_plot.posX,2)
                if (~isnan(round(matrix_to_plot.posX(irow,itime))) && ~isnan(round(matrix_to_plot.posY(irow,itime))))
                    hheatmap(ceil(matrix_to_plot.posX(irow,itime)),round(matrix_to_plot.posY(irow,itime)),itime) = hheatmap(ceil(matrix_to_plot.posX(irow,itime)),round(matrix_to_plot.posY(irow,itime)),itime)+1;
                end
            end
        end
        hheatmap(hheatmap==0)=NaN;

        hheatmap = squeeze(nanmean(hheatmap,3));

        hheatmap = imgaussfilt(hheatmap,.5);


        % Create figure
        figure1 = figure('Renderer', 'painters', 'Position', [0, 0,data_eye{1}.coordinates.wRect(3)-1, data_eye{1}.coordinates.wRect(4)-1]);
        hold on;

        image_file_1 = '1_5_5.png';
        transferimginfo = imfinfo(image_file_1);
        [image_file_1, ~, alpha] = imread(image_file_1);
        %     image_file_1 = imresize(image_file_1, [512 640]);  % Reduce size of image
        image_file_1 = rgb2gray(image_file_1);
        image_file_1 = imresize(image_file_1,[1024 1280]);

        % Get the size of the resized image
        [image_height, image_width] = size(image_file_1);

        % Define the size of the matrix
        matrix_height = 1024;
        matrix_width = 1280;

        % Calculate the top-left corner position to center the image
        top_left_y = floor((matrix_height - image_height) / 2) + 1;
        top_left_x = floor((matrix_width - image_width) / 2) + 1;

        % Create a matrix of zeros with the size of 1280x1024
        centered_matrix = zeros(matrix_height, matrix_width);

        % Insert the image into the center of the matrix
        centered_matrix(top_left_y:top_left_y+image_height-1, top_left_x:top_left_x+image_width-1) = image_file_1;

        ax1 = axes('Parent',figure1);
        ax2 = axes('Parent',figure1);

        set(ax1,'Visible','off');
        set(ax2,'Visible','off');

        I = imshow(fliplr(rot90(hheatmap,3)),'Parent',ax2);

        set(I,'AlphaData', .5); % Set transparency

        overlayColor = [1 0 0]; % RGB values for red

        II = imshow(centered_matrix,'Parent',ax1,'Colormap',hot);

        set(II,'AlphaData',.5);

        %which is the attended dimension (1 == window, 2 == rear wing, 3 == wheels

        if attend_dim == 2
            % Add a rectangle (frame) to the figure
            %             rectangle('Position', [x1, y1, rect_width, rect_height], 'EdgeColor', 'r', 'LineWidth', 2);

            hold on
            plot(ax2, x_1, y_1, 'r-', 'LineWidth', 2);

        elseif attend_dim == 1 % wheels

            shift_y = 10; % shift down by 10 pixels

            % Rear wheel
            x1_back = settings.wheel_back(1) + 25;
            x2_back = settings.wheel_back(3) + 25;
            y1_back = settings.wheel_back(2);
            y2_back = settings.wheel_back(4);
            cx_back = (x1_back + x2_back) / 2;
            cy_back = (y1_back + y2_back) / 2 + shift_y;
            r_back = 1.3*min((x2_back - x1_back), (y2_back - y1_back)) / 2;
            viscircles(ax2, [cx_back cy_back], r_back, 'Color', 'r', 'LineWidth', 2);

            % Front wheel
            x1_front = settings.wheel_front(1) - 25;
            x2_front = settings.wheel_front(3) - 25;
            y1_front = settings.wheel_front(2);
            y2_front = settings.wheel_front(4);
            cx_front = (x1_front + x2_front) / 2;
            cy_front = (y1_front + y2_front) / 2 + shift_y;
            r_front = 1.3*min((x2_front - x1_front), (y2_front - y1_front)) / 2;
            viscircles(ax2, [cx_front cy_front], r_front, 'Color', 'r', 'LineWidth', 2);

        elseif attend_dim == 3


            hold on
            plot(ax2, x_1, y_1, 'r-', 'LineWidth', 2);

        end


        title('one participant gaze position')

    end

    % find the amount of eye-data in the relevant region of interest

    % Reshape position vectors into 1D for inpolygon
    x_all = data_to_plot.posX(:);
    y_all = data_to_plot.posY(:);

    % Save attended and unattended ROIs separately in 1D trials
    attended_dim_1D = attend_dim;
    unattended_dims_1D = setdiff(1:3, attend_dim);


    for dim = 1:3
        if dim == 1  % Wheels
            shift_y = 10;
            x1 = settings.wheel_back(1) + 25;
            x2 = settings.wheel_back(3) + 25;
            y1 = settings.wheel_back(2);
            y2 = settings.wheel_back(4);
            cx_back = (x1 + x2) / 2;
            cy_back = (y1 + y2) / 2 + shift_y;
            r_back = 1.3 * min((x2 - x1), (y2 - y1)) / 2;

            x1f = settings.wheel_front(1) - 25;
            x2f = settings.wheel_front(3) - 25;
            y1f = settings.wheel_front(2);
            y2f = settings.wheel_front(4);
            cx_front = (x1f + x2f) / 2;
            cy_front = (y1f + y2f) / 2 + shift_y;
            r_front = 1.3 * min((x2f - x1f), (y2f - y1f)) / 2;

            dist_back = sqrt((data_to_plot.posX - cx_back).^2 + (data_to_plot.posY - cy_back).^2);
            dist_front = sqrt((data_to_plot.posX - cx_front).^2 + (data_to_plot.posY - cy_front).^2);

            eye_data_in_ROI_1D = dist_back <= r_back | dist_front <= r_front;

        elseif dim == 2  % Rear wing
            x_1 = settings.rear_wing_polygon.x;
            y_1 = settings.rear_wing_polygon.y;
            in_poly = inpolygon(data_to_plot.posX(:), data_to_plot.posY(:), x_1, y_1);
            eye_data_in_ROI_1D = reshape(in_poly, size(data_to_plot.posX));

        elseif dim == 3  % Window
            x_1 = settings.window_rectangle.x;
            y_1 = settings.window_rectangle.y;
            in_poly = inpolygon(data_to_plot.posX(:), data_to_plot.posY(:), x_1, y_1);
            eye_data_in_ROI_1D = reshape(in_poly, size(data_to_plot.posX));
        end

        if dim == attended_dim_1D
            main_result{isubject}.gaze_1D.attend{1} = eye_data_in_ROI_1D;
        else
            idx = find(unattended_dims_1D == dim);
            main_result{isubject}.gaze_1D.unattend{idx} = eye_data_in_ROI_1D;
        end
    end



    %     main_result{isubject}.gaze      = eye_data_in_ROI;
    %     main_result{isubject}.trlinfo   = trlinfo;

    trlinfo_1D = trlinfo;

    data_1D_x = data_to_plot.posX;
    data_1D_y = data_to_plot.posY;

    data_1D_fix_on  = data_to_plot.fix_on;
    data_1D_fix_off = data_to_plot.fix_off;
    data_1D_fix_dur = data_to_plot.fix_dur;
    data_1D_fix_x   = data_to_plot.fix_x;
    data_1D_fix_y   = data_to_plot.fix_y;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 2D %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    trlinfo = cell2mat(data_tmp.trialinfo);


    %% just take trials for 2D
    idx = [trlinfo.dimensions]==2;

    
    data.trialinfo = data_tmp.trialinfo(idx);

    data_eye_2 = data_eye(idx);

    trlinfo = cell2mat(data.trialinfo);

    nitems = size(data.trialinfo,1);


    reward_structure = [trlinfo.reward_structure];
   
    [unique_rew,~] = unique(reward_structure);

    eye_data_in_ROI_2D      = [];
    eye_data_in_ROI_2D_1    = [];
    data_2D_x               = [];
    data_2D_y               = [];

    data_2D_fix_on  = [];
    data_2D_fix_off = [];
    data_2D_fix_dur = [];
    data_2D_fix_x   = [];
    data_2D_fix_y   = [];
    data_rew        = [];
    for irew = 1:2
        rew_str_tmp = strcmp(reward_structure,unique_rew{irew});

        data_rew.trialinfo = data.trialinfo(rew_str_tmp);
        data_eye_rew = data_eye_2(rew_str_tmp);
   

        trlinfo = cell2mat(data_rew.trialinfo);

        nitems = size(data_rew.trialinfo,1);

        %% plot one participants x and y positions

        % centre data to fixation cross

        data_to_plot = [];


        data_to_plot.fix_on = NaN(numel(data_rew.trialinfo),40);
        data_to_plot.fix_off = NaN(numel(data_rew.trialinfo),40);
        data_to_plot.fix_dur = NaN(numel(data_rew.trialinfo),40);
        data_to_plot.fix_x = NaN(numel(data_rew.trialinfo),40);
        data_to_plot.fix_y = NaN(numel(data_rew.trialinfo),40);

        trial_lengths   = cellfun(@(x) length(x.posX), data_eye_rew);
        max_len         = max(trial_lengths);

        n_trials = numel(data_rew.trialinfo);
        data_to_plot.posX    = nan(n_trials, max_len);
        data_to_plot.posY    = nan(n_trials, max_len);

   
        for irow = 1:n_trials
            posX = data_eye_rew{irow}.posX;
            posY = data_eye_rew{irow}.posY;

            len = length(posX);
            data_to_plot.posX(irow, 1:len) = ceil(posX);
            data_to_plot.posY(irow, 1:len) = round(posY);

            data_to_plot.fix_on(irow, 1:length(data_eye_rew{irow}.fixation_start)) = data_eye_rew{irow}.fixation_start;
            data_to_plot.fix_off(irow, 1:length(data_eye_rew{irow}.fixation_end)) = data_eye_rew{irow}.fixation_end;
            data_to_plot.fix_dur(irow, 1:length(data_eye_rew{irow}.fixation_dur)) = data_eye_rew{irow}.fixation_dur;
            data_to_plot.fix_x(irow, 1:length(data_eye_rew{irow}.fixation_posX)) = ceil(data_eye_rew{irow}.fixation_posX);
            data_to_plot.fix_y(irow, 1:length(data_eye_rew{irow}.fixation_posY)) = ceil(data_eye_rew{irow}.fixation_posY);
        end

%         fprintf('All %d trials padded to max length = %d samples.\n', n_trials, max_len);



        % interpolate nans using linear interpolation
        data_to_plot.posX = interpolate_data(data_to_plot.posX);
        data_to_plot.posY = interpolate_data(data_to_plot.posY);


        RT = [trlinfo.reaction_time];
        TOI = linspace(-1,4,size(data_to_plot.posX,2));


        idx_time = NaN(size(RT,2),size(TOI,2));
        for irow = 1:size(RT,2)
            idx_time(irow,:)                = TOI < str2double(RT{irow})+2.5; % add 2.5 because it is after second cue onset
        end

        data_to_plot.posX(~idx_time) = NaN;
        data_to_plot.posY(~idx_time) = NaN;

        % restrict to time window for fixation

        idx_time = data_to_plot.fix_on > 0;

        data_to_plot.fix_x(~idx_time) = NaN;
        data_to_plot.fix_y(~idx_time) = NaN;

        % Take out out of bounds points
        data_to_plot.posX(data_to_plot.posX > 1280) = NaN;
        data_to_plot.posY(data_to_plot.posY > 1024) = NaN;

        data_to_plot.posX(data_to_plot.posX <= 0) = NaN;
        data_to_plot.posY(data_to_plot.posY <= 0) = NaN;

        data_to_plot.fix_x(data_to_plot.fix_x > 1280) = NaN;
        data_to_plot.fix_y(data_to_plot.fix_y > 1024) = NaN;

        data_to_plot.fix_x(data_to_plot.fix_x <= 0) = NaN;
        data_to_plot.fix_y(data_to_plot.fix_y <= 0) = NaN;



        att_tmp = unique_rew{irew};
        digits = regexp(att_tmp, '\d', 'match');
        digits = str2double(digits);

        matching_indices = [];
        for i = 1:numel(settings.dimensions)
            if ismember(settings.dimensions{i}, digits)
                matching_indices = [matching_indices, i];
            end
        end

        all_dim_pairs = settings.dimensions;

        % Define circle + polygon ROIs once
        shift_y = 10;
        x1b = settings.wheel_back(1) + 25;
        x2b = settings.wheel_back(3) + 25;
        y1b = settings.wheel_back(2);
        y2b = settings.wheel_back(4);
        cx_back = (x1b + x2b) / 2;
        cy_back = (y1b + y2b) / 2 + shift_y;
        r_back = 1.3 * min((x2b - x1b), (y2b - y1b)) / 2;

        x1f = settings.wheel_front(1) - 25;
        x2f = settings.wheel_front(3) - 25;
        y1f = settings.wheel_front(2);
        y2f = settings.wheel_front(4);
        cx_front = (x1f + x2f) / 2;
        cy_front = (y1f + y2f) / 2 + shift_y;
        r_front = 1.3 * min((x2f - x1f), (y2f - y1f)) / 2;

        dist_back = sqrt((data_to_plot.posX - cx_back).^2 + (data_to_plot.posY - cy_back).^2);
        dist_front = sqrt((data_to_plot.posX - cx_front).^2 + (data_to_plot.posY - cy_front).^2);
        in_wheel_back = dist_back <= r_back;
        in_wheel_front = dist_front <= r_front;

        in_window = reshape(inpolygon(data_to_plot.posX(:), data_to_plot.posY(:), ...
            settings.window_rectangle.x, settings.window_rectangle.y), size(data_to_plot.posX));
        in_rearwing = reshape(inpolygon(data_to_plot.posX(:), data_to_plot.posY(:), ...
            settings.rear_wing_polygon.x, settings.rear_wing_polygon.y), size(data_to_plot.posX));

        attended_dims = sort(digits); % the current trial's attended dimensions
        counter_unattend = 1;

        for pair_i = 1:numel(all_dim_pairs)
            dim_pair = all_dim_pairs{pair_i};

            % Find dimensions in this pair that are NOT attended
            dims_not_attended = setdiff(dim_pair, attended_dims);

            % If no dimensions left (both were attended), skip
            if isempty(dims_not_attended)
                continue;
            end

            eye_data_in_ROI = false(size(data_to_plot.posX));

            % Now only build mask for the non-attended dimensions
            for dim = dims_not_attended
                if dim == 1
                    eye_data_in_ROI = eye_data_in_ROI | in_wheel_back | in_wheel_front;
                elseif dim == 2
                    eye_data_in_ROI = eye_data_in_ROI | in_rearwing;
                elseif dim == 3
                    eye_data_in_ROI = eye_data_in_ROI | in_window;
                end
            end

            main_result{isubject}.gaze.unattend{counter_unattend, irew} = eye_data_in_ROI;
            counter_unattend = counter_unattend+1;
        end

        % Now separately save attended ROI
        eye_data_in_ROI = false(size(data_to_plot.posX));
        for dim = attended_dims
            if dim == 1
                eye_data_in_ROI = eye_data_in_ROI | in_wheel_back | in_wheel_front;
            elseif dim == 2
                eye_data_in_ROI = eye_data_in_ROI | in_rearwing;
            elseif dim == 3
                eye_data_in_ROI = eye_data_in_ROI | in_window;
            end
        end
        main_result{isubject}.gaze.attend{1, irew} = eye_data_in_ROI;



          % Assign based on reward index
        if irew == 1
            trlinfo_2D = trlinfo;
           
        elseif irew == 2
            trlinfo_2D_1 = trlinfo;
           
        end

        % Append data
        data_2D_x       = [data_2D_x; data_to_plot.posX];
        data_2D_y       = [data_2D_y; data_to_plot.posY];
        data_2D_fix_on  = [data_2D_fix_on; data_to_plot.fix_on];
        data_2D_fix_off = [data_2D_fix_off; data_to_plot.fix_off];
        data_2D_fix_dur = [data_2D_fix_dur; data_to_plot.fix_dur];
        data_2D_fix_x   = [data_2D_fix_x; data_to_plot.fix_x];
        data_2D_fix_y   = [data_2D_fix_y; data_to_plot.fix_y];

    end

    eye_data_in_ROI_1D_attend   = main_result{isubject}.gaze_1D.attend{1, 1};
    eye_data_in_ROI_1D_unattend = (main_result{isubject}.gaze_1D.unattend{1, 1}+main_result{isubject}.gaze_1D.unattend{1, 2})/2;

    eye_data_in_ROI_2D_attend_1   = main_result{isubject}.gaze.attend{1, 1};
    eye_data_in_ROI_2D_attend_2   = main_result{isubject}.gaze.attend{1, 2};
    eye_data_in_ROI_2D_unattend_1 = (main_result{isubject}.gaze.unattend{1, 1}+main_result{isubject}.gaze.unattend{2, 1})/2;
    eye_data_in_ROI_2D_unattend_2 = (main_result{isubject}.gaze.unattend{1, 2}+main_result{isubject}.gaze.unattend{2, 2})/2;
    
    main_result{isubject}.gaze_attend   = [eye_data_in_ROI_1D_attend;eye_data_in_ROI_2D_attend_1;eye_data_in_ROI_2D_attend_2];
    main_result{isubject}.gaze_unattend = [eye_data_in_ROI_1D_unattend;eye_data_in_ROI_2D_unattend_1;eye_data_in_ROI_2D_unattend_2];
    main_result{isubject}.posX          = [data_1D_x;data_2D_x];
    main_result{isubject}.posY          = [data_1D_y;data_2D_y];
    main_result{isubject}.trlinfo       = [trlinfo_1D;trlinfo_2D;trlinfo_2D_1];
    main_result{isubject}.fix_on        = [data_1D_fix_on;data_2D_fix_on];
    main_result{isubject}.fix_off       = [data_1D_fix_off;data_2D_fix_off];
    main_result{isubject}.fix_dur       = [data_1D_fix_dur;data_2D_fix_dur];
    main_result{isubject}.fix_x         = [data_1D_fix_x;data_2D_fix_x];
    main_result{isubject}.fix_y         = [data_1D_fix_y;data_2D_fix_y];


    %         clearvars -except settings isubject main_result

end

delete(gcp);

return

%% PLOT different conditions


timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = [nearest(timeaxis, 0):nearest(timeaxis, 2), nearest(timeaxis, 2.5):nearest(timeaxis, 4)];

TOI = [nearest(timeaxis, 0):nearest(timeaxis, 4)];



TOI_baseline = nearest(timeaxis,-.2):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);


% Check per trial within a context how many dimensions were attended to. 

attend_one_all_1D       = [];
unattend_one_all_1D       = [];
unattend_two_all_1D       = [];

attend_one_all_2D       = [];
unattend_one_all_2D       = [];
unattend_two_all_2D       = [];

for isubject = 1:length(settings.subjects)

    attend_one_1D = [];
    unattend_one_1D = [];
    unattend_two_1D = [];

    attend_one_2D = [];
    unattend_one_2D = [];
    unattend_two_2D = [];
  
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure);
    reward_structure(1) = [];

    [unique_rew,~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure,unique_rew{1});

    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

   
    for ichar = 1:8

        

        idx = [trl_info_1.trial_nu_within_char] == ichar;
        tmp = double(main_result{isubject}.gaze_1D.attend{1, 1}(idx,TOI));
        attend_one_1D(ichar,:) = mean(any(tmp, 2));

        tmp = double(main_result{isubject}.gaze_1D.unattend{1, 1}(idx,TOI));
        unattend_one_1D(ichar,:) = mean(any(tmp, 2));

        tmp = double(main_result{isubject}.gaze_1D.unattend{1, 2}(idx,TOI));
        unattend_two_1D(ichar,:) = mean(any(tmp, 2));






        idx = [trl_info_2_1.trial_nu_within_char] == ichar;
        tmp = any(double(main_result{isubject}.gaze.attend{1, 1}(idx,TOI)),2);
        idx = [trl_info_2_2.trial_nu_within_char] == ichar;
        tmp2 = any(double(main_result{isubject}.gaze.attend{1, 2}(idx,TOI)),2);


        attend_one_2D(ichar,:) = mean([tmp;tmp2]);


        idx = [trl_info_2_1.trial_nu_within_char] == ichar;
        tmp = any(double(main_result{isubject}.gaze.unattend{1, 1}(idx,TOI)),2);
        tmp2 = any(double(main_result{isubject}.gaze.unattend{2, 1}(idx,TOI)),2);

        unattend_one_2D(ichar,:) = mean([tmp;tmp2]);

        
        idx = [trl_info_2_2.trial_nu_within_char] == ichar;
        tmp = any(double(main_result{isubject}.gaze.unattend{1, 2}(idx,TOI)),2);
        tmp2 = any(double(main_result{isubject}.gaze.unattend{2, 2}(idx,TOI)),2);

        unattend_two_2D(ichar,:) = mean([tmp;tmp2]);



    end

    attend_one_all_1D(isubject,:) = attend_one_1D;
    unattend_one_all_1D(isubject,:) = unattend_one_1D;
    unattend_two_all_1D(isubject,:) = unattend_two_1D;

    attend_two_all_2D(isubject,:) = attend_one_2D;
    unattend_one_all_2D(isubject,:) = unattend_one_2D;
    unattend_two_all_2D(isubject,:) = unattend_two_2D;
end



rfi_1D = attend_one_all_1D ./ (attend_one_all_1D + unattend_one_all_1D + unattend_two_all_1D);
rfi_2D = attend_two_all_2D ./ (attend_two_all_2D + unattend_one_all_2D + unattend_two_all_2D);


mean_rfi_1D = mean(rfi_1D, 1);
sem_rfi_1D = std(rfi_1D, 0, 1) / sqrt(size(rfi_1D, 1));

mean_rfi_2D = mean(rfi_2D, 1);
sem_rfi_2D = std(rfi_2D, 0, 1) / sqrt(size(rfi_2D, 1));

figure; hold on;
errorbar(1:8, mean_rfi_1D, sem_rfi_1D, '-o', 'DisplayName', '1D');
errorbar(1:8, mean_rfi_2D, sem_rfi_2D, '-o', 'DisplayName', '2D');
xlabel('Trial within Context');
ylabel('Relative Fixation Index (RFI)');
title('Selectivity of Attention Over Trials');
ylim([0.3 .7]);
legend;



%% absolute number fixated per trial within a context
timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));


TOI = [nearest(timeaxis, 2.5):nearest(timeaxis, 4)];

n_dims_fixated_all_1D = [];
n_dims_fixated_all_2D = [];

for isubject = 1:length(settings.subjects)

    % -------- 1D trials -------- %
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI)), 2);
        unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI)), 2);
        unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI)), 2);

        n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
        n_dims_fixated_1D(ichar) = mean(n_fixated);
    end

    % -------- 2D trials -------- %
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

for ichar = 1:8

    % ----- First reward structure -----
    idx_1 = [trl_info_2_1.trial_nu_within_char] == ichar;

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI)), 2);       % attended dim 1
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI)), 2);     % irrelevant dim 1
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI)), 2);     % irrelevant dim 2

    n_fixated_1 = a1 + u1 + u2;

    % ----- Second reward structure -----
    idx_2 = [trl_info_2_2.trial_nu_within_char] == ichar;

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI)), 2);       % attended dim 2
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI)), 2);     % irrelevant dim 1
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI)), 2);     % irrelevant dim 2

    n_fixated_2 = a2 + u3 + u4;

    % Combine all trial-wise fixations across the two conditions
    n_fixated_all = [n_fixated_1; n_fixated_2];

    % Average number of dimensions fixated at this trial position
    n_dims_fixated_2D(ichar) = mean(n_fixated_all);
end


    % Store results
    n_dims_fixated_all_1D(isubject,:) = n_dims_fixated_1D;
    n_dims_fixated_all_2D(isubject,:) = n_dims_fixated_2D;
end

late_all  = (n_dims_fixated_all_1D  + n_dims_fixated_all_2D) ./ 2;

% 
% 
% mean_1D = nanmean(n_dims_fixated_all_1D, 1);
% sem_1D = nanstd(n_dims_fixated_all_1D, 0, 1) / sqrt(size(n_dims_fixated_all_1D, 1));
% 
% % 2D
% mean_2D = nanmean(n_dims_fixated_all_2D, 1);
% sem_2D = nanstd(n_dims_fixated_all_2D, 0, 1) / sqrt(size(n_dims_fixated_all_2D, 1));
% 
% figure; hold on;
% shadedErrorBar(1:8, mean_1D, sem_1D, 'k');
% shadedErrorBar(1:8, mean_2D, sem_2D, 'k');
% xlabel('Trial within Context');
% ylabel('Avg. Number of Dimensions Fixated');
% title('Selective Attention Across Trials');
% ylim([1 3]);




timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));


TOI = [nearest(timeaxis, 0):nearest(timeaxis, 2), nearest(timeaxis, 2.5):nearest(timeaxis, 4)];

TOI = [nearest(timeaxis, 0):nearest(timeaxis, 2)];




n_dims_fixated_all_1D = [];
n_dims_fixated_all_2D = [];

for isubject = 1:length(settings.subjects)

    % -------- 1D trials -------- %
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI)), 2);
        unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI)), 2);
        unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI)), 2);

        n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
        n_dims_fixated_1D(ichar) = mean(n_fixated);
    end

    % -------- 2D trials -------- %
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

for ichar = 1:8

    % ----- First reward structure -----
    idx_1 = [trl_info_2_1.trial_nu_within_char] == ichar;

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI)), 2);       % attended dim 1
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI)), 2);     % irrelevant dim 1
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI)), 2);     % irrelevant dim 2

    n_fixated_1 = a1 + u1 + u2;

    % ----- Second reward structure -----
    idx_2 = [trl_info_2_2.trial_nu_within_char] == ichar;

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI)), 2);       % attended dim 2
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI)), 2);     % irrelevant dim 1
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI)), 2);     % irrelevant dim 2

    n_fixated_2 = a2 + u3 + u4;

    % Combine all trial-wise fixations across the two conditions
    n_fixated_all = [n_fixated_1; n_fixated_2];

    % Average number of dimensions fixated at this trial position
    n_dims_fixated_2D(ichar) = mean(n_fixated_all);
end


    % Store results
    n_dims_fixated_all_1D(isubject,:) = n_dims_fixated_1D;
    n_dims_fixated_all_2D(isubject,:) = n_dims_fixated_2D;
end

early_all = (n_dims_fixated_all_1D + n_dims_fixated_all_2D) ./ 2;

color1 = settings.colour_scheme_1(7, :);   % 1D trials color
color2 = settings.colour_scheme_1(23, :);  % 2D trials color

% 
mean_early = nanmean(early_all, 1);
sem_early = nanstd(early_all, 0, 1) / sqrt(size(early_all, 1));

% 2D
mean_late = nanmean(late_all, 1);
sem_late = nanstd(late_all, 0, 1) / sqrt(size(late_all, 1));

hold on;
shadedErrorBar(1:8, mean_early, sem_early, {'markerfacecolor',color1})
shadedErrorBar(1:8, mean_late, sem_late,  {'markerfacecolor',color2})
xlabel('Trial within Context');
ylabel('Avg. Number of Dimensions Fixated');
title('Selective Attention Across Trials');

ylim([1 2.2]);



% ------------------------------
% Statistics
% ------------------------------
[a,b,c,d] = ttest(early_all, late_all);
disp('Paired t-test Early vs Late:');
disp(['p = ' num2str(b)]);

disp('Means:');
disp(['Early: ' num2str(mean(early_all))]);
disp(['Late: ' num2str(mean(late_all))]);



%% average across trials:

% ===============================================
% First, Early Phase: 0–2 seconds
% ===============================================
timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI_early = nearest(timeaxis,0) : nearest(timeaxis,2);

n_dims_fix_early_1D = [];
n_dims_fix_early_2D = [];

for isubject = 1:length(settings.subjects)

    % --- 1D trials
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    idx = true(size(trl_info_1)); % use all 1D trials
    attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI_early)), 2);
    unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI_early)), 2);
    unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI_early)), 2);
    n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
    n_dims_fix_early_1D(isubject,1) = nanmean(n_fixated);

    % --- 2D trials
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);
    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    idx_1 = true(size(trl_info_2_1));
    idx_2 = true(size(trl_info_2_2));
    
    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI_early)),2);
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI_early)),2);
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI_early)),2);

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI_early)),2);
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI_early)),2);
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI_early)),2);

    n_fixated = [a1+u1+u2; a2+u3+u4];
    n_dims_fix_early_2D(isubject,1) = nanmean(n_fixated);
end

% ===============================================
% Now, Late Phase: 2.5–4 seconds
% ===============================================
TOI_late = nearest(timeaxis,2.5) : nearest(timeaxis,4);

n_dims_fix_late_1D = [];
n_dims_fix_late_2D = [];

for isubject = 1:length(settings.subjects)

    % --- 1D trials
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    idx = true(size(trl_info_1));
    attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI_late)), 2);
    unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI_late)), 2);
    unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI_late)), 2);
    n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
    n_dims_fix_late_1D(isubject,1) = nanmean(n_fixated);

    % --- 2D trials
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);
    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    idx_1 = true(size(trl_info_2_1));
    idx_2 = true(size(trl_info_2_2));

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI_late)),2);
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI_late)),2);
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI_late)),2);

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI_late)),2);
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI_late)),2);
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI_late)),2);

    n_fixated = [a1+u1+u2; a2+u3+u4];
    n_dims_fix_late_2D(isubject,1) = nanmean(n_fixated);
end

% ===============================================
% Now, combine and boxplot
% ===============================================

% --------------------------
% Prepare data
% --------------------------
m = [n_dims_fix_early_1D, n_dims_fix_late_1D, n_dims_fix_early_2D, n_dims_fix_late_2D]; % [subjects x 4]

color1 = settings.colour_scheme_1(7, :);   % 1D trials color
color2 = settings.colour_scheme_1(23, :);  % 2D trials color

figure; hold on;

% Settings
marker_size = 75;
density_scale = 0.8;

% Plot 1D early
scatter(0.3, m(:,1), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color2, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,1));
fill(0.2 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color2);

% Plot 1D late
scatter(1.2, m(:,2), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color1, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,2));
fill(1.1 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color1);

% Plot 2D early
scatter(2.1, m(:,3), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color2, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,3));
fill(2.0 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color2);

% Plot 2D late
scatter(3.0, m(:,4), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color1, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,4));
fill(2.9 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color1);

% --------------------------
% Plot formatting
% --------------------------
set(gca,'XTick',[0.3, 1.2, 2.1, 3.0]);
set(gca,'XTickLabel',{'1D Early','1D Late','2D Early','2D Late'});
ylabel('Avg. Number of Dimensions attended to');
ylim([0 4]);
xlim([-0.5 3.5]);
title('Selective Attention Early vs Late (1D vs 2D)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
grid on;
box off;


[a,b,c,d] = ttest(m(:,1),m(:,2))

[a,b,c,d] = ttest(m(:,3),m(:,4))


mean(m)


% ------------------------------------------------
% Combine 1D and 2D for Early and Late separately
% ------------------------------------------------
early = mean([n_dims_fix_early_1D, n_dims_fix_early_2D], 2); % average across 1D + 2D for Early
late  = mean([n_dims_fix_late_1D,  n_dims_fix_late_2D], 2);  % average across 1D + 2D for Late

m = [early, late]; % subjects × 2

color_early = settings.colour_scheme_1(7,:);    % Color for Early (same as 1D color)
color_late  = settings.colour_scheme_1(23,:);   % Color for Late (same as 2D color)

% ---------------------
% Make plot
% ---------------------
figure; hold on;
marker_size = 75;
density_scale = 0.8;

% Plot Early
scatter(0.6, m(:,1), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_early, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,1));
fill(0.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_early);

% Plot Late
scatter(1.6, m(:,2), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_late, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,2));
fill(1.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_late);

% ---------------------
% Formatting
% ---------------------
set(gca, 'XTick', [0.6, 1.6]);
set(gca, 'XTickLabel', {'Early','Late'});
ylabel('Avg. Number of Dimensions Attended To');
ylim([0 4]);
xlim([-0.5 2]);
title('Selective Attention: Early vs Late (1D + 2D Combined)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
grid on;
box off;

% ---------------------
% Stats
% ---------------------
[h,p,~,stats] = ttest(m(:,1), m(:,2));
disp(['t(',num2str(stats.df),') = ',num2str(stats.tstat),', p = ',num2str(p)]);

disp('Means:');
disp(mean(m,1));



%% for fixations instead
n_dims_fixated_all_1D_fix_early = [];
n_dims_fixated_all_2D_fix_early = [];

time_for_fix = [0, 2];

for isubject = 1:length(settings.subjects)

    % ----------- 1D TRIALS -----------
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    fix_x_trials = cat(1, main_result{isubject}.fix_x(dim_1,:));
    fix_y_trials = cat(1, main_result{isubject}.fix_y(dim_1,:));
    fix_on_trials = cat(1, main_result{isubject}.fix_on(dim_1,:));
    
    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        fix_x_trials_char = fix_x_trials(idx,:);
        fix_y_trials_char = fix_y_trials(idx,:);
        fix_on_trials_char = fix_on_trials(idx,:);
        trl_info_char = trl_info_1(idx);

        dims_fixated_per_trial = nan(size(fix_x_trials_char,1), 1);

        for itrial = 1:size(fix_x_trials_char,1)
            fix_x_now = fix_x_trials_char(itrial,:);
            fix_y_now = fix_y_trials_char(itrial,:);
            fix_on_now = fix_on_trials_char(itrial,:);

            valid_fixations = (fix_on_now >= time_for_fix(1) & fix_on_now <= time_for_fix(2));
            fix_x_now = fix_x_now(valid_fixations);
            fix_y_now = fix_y_now(valid_fixations);

            dims_fixated = false(1,3); % [wheel, wing, window]

            % Wheels
            shift_y = 10;
            cx_back = mean([settings.wheel_back(1)+25, settings.wheel_back(3)+25]);
            cy_back = mean([settings.wheel_back(2), settings.wheel_back(4)]) + shift_y;
            r_back = 1.3 * min(diff(settings.wheel_back([1,3])), diff(settings.wheel_back([2,4]))) / 2;

            cx_front = mean([settings.wheel_front(1)-25, settings.wheel_front(3)-25]);
            cy_front = mean([settings.wheel_front(2), settings.wheel_front(4)]) + shift_y;
            r_front = 1.3 * min(diff(settings.wheel_front([1,3])), diff(settings.wheel_front([2,4]))) / 2;

            in_back_wheel = (fix_x_now - cx_back).^2 + (fix_y_now - cy_back).^2 <= r_back^2;
            in_front_wheel = (fix_x_now - cx_front).^2 + (fix_y_now - cy_front).^2 <= r_front^2;
            if any(in_back_wheel) || any(in_front_wheel)
                dims_fixated(1) = true;
            end

            % Rear wing
            if any(inpolygon(fix_x_now, fix_y_now, settings.rear_wing_polygon.x, settings.rear_wing_polygon.y))
                dims_fixated(2) = true;
            end

            % Window
            if any(inpolygon(fix_x_now, fix_y_now, settings.window_rectangle.x, settings.window_rectangle.y))
                dims_fixated(3) = true;
            end

            % Get attended dimension
            attended_dim = str2double(regexp(trl_info_char(itrial).reward_structure{:}, '\d', 'match'));
%             dims_fixated_per_trial(itrial) = sum(dims_fixated(attended_dim));
            dims_fixated_per_trial(itrial) = sum(dims_fixated);
        end
        dims_fixated_per_trial(dims_fixated_per_trial==0)= NaN;

        n_dims_fixated_1D(ichar) = nanmean(dims_fixated_per_trial);
    end

    n_dims_fixated_2D(isnan(n_dims_fixated_1D)) = 0;

    n_dims_fixated_all_1D_fix_early(isubject,:) = n_dims_fixated_1D;

    % ----------- 2D TRIALS -----------
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    fix_x_trials = cat(1, main_result{isubject}.fix_x(dim_2,:));
    fix_y_trials = cat(1, main_result{isubject}.fix_y(dim_2,:));
    fix_on_trials = cat(1, main_result{isubject}.fix_on(dim_2,:));

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    fix_x_trials_2_1 = fix_x_trials(rew_str_tmp,:);
    fix_y_trials_2_1 = fix_y_trials(rew_str_tmp,:);
    fix_on_trials_2_1 = fix_on_trials(rew_str_tmp,:);

    fix_x_trials_2_2 = fix_x_trials(~rew_str_tmp,:);
    fix_y_trials_2_2 = fix_y_trials(~rew_str_tmp,:);
    fix_on_trials_2_2 = fix_on_trials(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

    for ichar = 1:8

        % First reward
        idx1 = [trl_info_2_1.trial_nu_within_char] == ichar;
        fix_x_trials_char_1 = fix_x_trials_2_1(idx1,:);
        fix_y_trials_char_1 = fix_y_trials_2_1(idx1,:);
        fix_on_trials_char_1 = fix_on_trials_2_1(idx1,:);
        trl_info_char_1 = trl_info_2_1(idx1);

        % Second reward
        idx2 = [trl_info_2_2.trial_nu_within_char] == ichar;
        fix_x_trials_char_2 = fix_x_trials_2_2(idx2,:);
        fix_y_trials_char_2 = fix_y_trials_2_2(idx2,:);
        fix_on_trials_char_2 = fix_on_trials_2_2(idx2,:);
        trl_info_char_2 = trl_info_2_2(idx2);

        dims_fixated_per_trial = [];

        for reward_fix = {{fix_x_trials_char_1, fix_y_trials_char_1, fix_on_trials_char_1, trl_info_char_1}, ...
                          {fix_x_trials_char_2, fix_y_trials_char_2, fix_on_trials_char_2, trl_info_char_2}}

            fix_x_trials = reward_fix{1}{1};
            fix_y_trials = reward_fix{1}{2};
            fix_on_trials = reward_fix{1}{3};
            trl_info_trials = reward_fix{1}{4};

            for itrial = 1:size(fix_x_trials,1)
                fix_x_now = fix_x_trials(itrial,:);
                fix_y_now = fix_y_trials(itrial,:);
                fix_on_now = fix_on_trials(itrial,:);

                valid_fixations = (fix_on_now >= time_for_fix(1) & fix_on_now <= time_for_fix(2));
                fix_x_now = fix_x_now(valid_fixations);
                fix_y_now = fix_y_now(valid_fixations);

                dims_fixated = false(1,3);

                % Wheels
                shift_y = 10;
                cx_back = mean([settings.wheel_back(1)+25, settings.wheel_back(3)+25]);
                cy_back = mean([settings.wheel_back(2), settings.wheel_back(4)]) + shift_y;
                r_back = 1.3 * min(diff(settings.wheel_back([1,3])), diff(settings.wheel_back([2,4]))) / 2;

                cx_front = mean([settings.wheel_front(1)-25, settings.wheel_front(3)-25]);
                cy_front = mean([settings.wheel_front(2), settings.wheel_front(4)]) + shift_y;
                r_front = 1.3 * min(diff(settings.wheel_front([1,3])), diff(settings.wheel_front([2,4]))) / 2;

                in_back_wheel = (fix_x_now - cx_back).^2 + (fix_y_now - cy_back).^2 <= r_back^2;
                in_front_wheel = (fix_x_now - cx_front).^2 + (fix_y_now - cy_front).^2 <= r_front^2;
                if any(in_back_wheel) || any(in_front_wheel)
                    dims_fixated(1) = true;
                end

                if any(inpolygon(fix_x_now, fix_y_now, settings.rear_wing_polygon.x, settings.rear_wing_polygon.y))
                    dims_fixated(2) = true;
                end

                if any(inpolygon(fix_x_now, fix_y_now, settings.window_rectangle.x, settings.window_rectangle.y))
                    dims_fixated(3) = true;
                end

                % Get attended dimensions
                attended_dims = str2double(regexp(trl_info_trials(itrial).reward_structure{:}, '\d', 'match'));

%                 dims_fixated_per_trial(end+1,1) = sum(dims_fixated(attended_dims));
                dims_fixated_per_trial(end+1,1) = sum(dims_fixated);
            end
        end
        dims_fixated_per_trial(dims_fixated_per_trial==0)= NaN;

        n_dims_fixated_2D(ichar) = nanmean(dims_fixated_per_trial);
    end

    n_dims_fixated_2D(isnan(n_dims_fixated_2D)) = 0;

    n_dims_fixated_all_2D_fix_early(isubject,:) = n_dims_fixated_2D;
end


% late
n_dims_fixated_all_1D_fix_late = [];
n_dims_fixated_all_2D_fix_late = [];

time_for_fix = 2.5;

for isubject = 1:length(settings.subjects)

    % ----------- 1D TRIALS -----------
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    fix_x_trials = cat(1, main_result{isubject}.fix_x(dim_1,:));
    fix_y_trials = cat(1, main_result{isubject}.fix_y(dim_1,:));
    fix_on_trials = cat(1, main_result{isubject}.fix_on(dim_1,:));
    
    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        fix_x_trials_char = fix_x_trials(idx,:);
        fix_y_trials_char = fix_y_trials(idx,:);
        fix_on_trials_char = fix_on_trials(idx,:);
        trl_info_char = trl_info_1(idx);

        dims_fixated_per_trial = nan(size(fix_x_trials_char,1), 1);

        for itrial = 1:size(fix_x_trials_char,1)
            fix_x_now = fix_x_trials_char(itrial,:);
            fix_y_now = fix_y_trials_char(itrial,:);
            fix_on_now = fix_on_trials_char(itrial,:);

            valid_fixations = fix_on_now >= time_for_fix;
            fix_x_now = fix_x_now(valid_fixations);
            fix_y_now = fix_y_now(valid_fixations);

            dims_fixated = false(1,3); % [wheel, wing, window]

            % Wheels
            shift_y = 10;
            cx_back = mean([settings.wheel_back(1)+25, settings.wheel_back(3)+25]);
            cy_back = mean([settings.wheel_back(2), settings.wheel_back(4)]) + shift_y;
            r_back = 1.3 * min(diff(settings.wheel_back([1,3])), diff(settings.wheel_back([2,4]))) / 2;

            cx_front = mean([settings.wheel_front(1)-25, settings.wheel_front(3)-25]);
            cy_front = mean([settings.wheel_front(2), settings.wheel_front(4)]) + shift_y;
            r_front = 1.3 * min(diff(settings.wheel_front([1,3])), diff(settings.wheel_front([2,4]))) / 2;

            in_back_wheel = (fix_x_now - cx_back).^2 + (fix_y_now - cy_back).^2 <= r_back^2;
            in_front_wheel = (fix_x_now - cx_front).^2 + (fix_y_now - cy_front).^2 <= r_front^2;
            if any(in_back_wheel) || any(in_front_wheel)
                dims_fixated(1) = true;
            end

            % Rear wing
            if any(inpolygon(fix_x_now, fix_y_now, settings.rear_wing_polygon.x, settings.rear_wing_polygon.y))
                dims_fixated(2) = true;
            end

            % Window
            if any(inpolygon(fix_x_now, fix_y_now, settings.window_rectangle.x, settings.window_rectangle.y))
                dims_fixated(3) = true;
            end

            % Get attended dimension
            attended_dim = str2double(regexp(trl_info_char(itrial).reward_structure{:}, '\d', 'match'));
%             dims_fixated_per_trial(itrial) = sum(dims_fixated(attended_dim));
            dims_fixated_per_trial(itrial) = sum(dims_fixated);
        end
        dims_fixated_per_trial(dims_fixated_per_trial==0)= NaN;

        n_dims_fixated_1D(ichar) = nanmean(dims_fixated_per_trial);
    end
     n_dims_fixated_1D(isnan(n_dims_fixated_1D)) = 0;

    n_dims_fixated_all_1D_fix_late(isubject,:) = n_dims_fixated_1D;

    % ----------- 2D TRIALS -----------
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    fix_x_trials = cat(1, main_result{isubject}.fix_x(dim_2,:));
    fix_y_trials = cat(1, main_result{isubject}.fix_y(dim_2,:));
    fix_on_trials = cat(1, main_result{isubject}.fix_on(dim_2,:));

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    fix_x_trials_2_1 = fix_x_trials(rew_str_tmp,:);
    fix_y_trials_2_1 = fix_y_trials(rew_str_tmp,:);
    fix_on_trials_2_1 = fix_on_trials(rew_str_tmp,:);

    fix_x_trials_2_2 = fix_x_trials(~rew_str_tmp,:);
    fix_y_trials_2_2 = fix_y_trials(~rew_str_tmp,:);
    fix_on_trials_2_2 = fix_on_trials(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

    for ichar = 1:8

        % First reward
        idx1 = [trl_info_2_1.trial_nu_within_char] == ichar;
        fix_x_trials_char_1 = fix_x_trials_2_1(idx1,:);
        fix_y_trials_char_1 = fix_y_trials_2_1(idx1,:);
        fix_on_trials_char_1 = fix_on_trials_2_1(idx1,:);
        trl_info_char_1 = trl_info_2_1(idx1);

        % Second reward
        idx2 = [trl_info_2_2.trial_nu_within_char] == ichar;
        fix_x_trials_char_2 = fix_x_trials_2_2(idx2,:);
        fix_y_trials_char_2 = fix_y_trials_2_2(idx2,:);
        fix_on_trials_char_2 = fix_on_trials_2_2(idx2,:);
        trl_info_char_2 = trl_info_2_2(idx2);

        dims_fixated_per_trial = [];

        for reward_fix = {{fix_x_trials_char_1, fix_y_trials_char_1, fix_on_trials_char_1, trl_info_char_1}, ...
                          {fix_x_trials_char_2, fix_y_trials_char_2, fix_on_trials_char_2, trl_info_char_2}}

            fix_x_trials = reward_fix{1}{1};
            fix_y_trials = reward_fix{1}{2};
            fix_on_trials = reward_fix{1}{3};
            trl_info_trials = reward_fix{1}{4};

            for itrial = 1:size(fix_x_trials,1)
                fix_x_now = fix_x_trials(itrial,:);
                fix_y_now = fix_y_trials(itrial,:);
                fix_on_now = fix_on_trials(itrial,:);

                valid_fixations = fix_on_now >= time_for_fix;
                fix_x_now = fix_x_now(valid_fixations);
                fix_y_now = fix_y_now(valid_fixations);

                dims_fixated = false(1,3);

                % Wheels
                shift_y = 10;
                cx_back = mean([settings.wheel_back(1)+25, settings.wheel_back(3)+25]);
                cy_back = mean([settings.wheel_back(2), settings.wheel_back(4)]) + shift_y;
                r_back = 1.3 * min(diff(settings.wheel_back([1,3])), diff(settings.wheel_back([2,4]))) / 2;

                cx_front = mean([settings.wheel_front(1)-25, settings.wheel_front(3)-25]);
                cy_front = mean([settings.wheel_front(2), settings.wheel_front(4)]) + shift_y;
                r_front = 1.3 * min(diff(settings.wheel_front([1,3])), diff(settings.wheel_front([2,4]))) / 2;

                in_back_wheel = (fix_x_now - cx_back).^2 + (fix_y_now - cy_back).^2 <= r_back^2;
                in_front_wheel = (fix_x_now - cx_front).^2 + (fix_y_now - cy_front).^2 <= r_front^2;
                if any(in_back_wheel) || any(in_front_wheel)
                    dims_fixated(1) = true;
                end

                if any(inpolygon(fix_x_now, fix_y_now, settings.rear_wing_polygon.x, settings.rear_wing_polygon.y))
                    dims_fixated(2) = true;
                end

                if any(inpolygon(fix_x_now, fix_y_now, settings.window_rectangle.x, settings.window_rectangle.y))
                    dims_fixated(3) = true;
                end

                % Get attended dimensions
                attended_dims = str2double(regexp(trl_info_trials(itrial).reward_structure{:}, '\d', 'match'));

%                 dims_fixated_per_trial(end+1,1) = sum(dims_fixated(attended_dims));
                dims_fixated_per_trial(end+1,1) = sum(dims_fixated);
            end
        end
        dims_fixated_per_trial(dims_fixated_per_trial==0)= NaN;

        n_dims_fixated_2D(ichar) = nanmean(dims_fixated_per_trial);
    end

    n_dims_fixated_2D(isnan(n_dims_fixated_2D)) = 0;
    n_dims_fixated_all_2D_fix_late(isubject,:) = n_dims_fixated_2D;
end



% ------------------------------------------------
% Combine 1D and 2D for Early and Late separately
% ------------------------------------------------
early = mean([n_dims_fixated_all_1D_fix_early, n_dims_fixated_all_2D_fix_early], 2); % average across 1D + 2D for Early
late  = mean([n_dims_fixated_all_1D_fix_late,  n_dims_fixated_all_2D_fix_late], 2);  % average across 1D + 2D for Late

m = [early, late]; % subjects × 2

color_early = settings.colour_scheme_1(7,:);    % Color for Early (same as 1D color)
color_late  = settings.colour_scheme_1(23,:);   % Color for Late (same as 2D color)

% ---------------------
% Make plot
% ---------------------
figure; hold on;
marker_size = 75;
density_scale = 0.8;

% Plot Early
scatter(0.6, m(:,1), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_early, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,1));
fill(0.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_early);

% Plot Late
scatter(1.6, m(:,2), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_late, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,2));
fill(1.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_late);

% ---------------------
% Formatting
% ---------------------
set(gca, 'XTick', [0.6, 1.6]);
set(gca, 'XTickLabel', {'Early','Late'});
ylabel('Avg. Number of Dimensions Attended To');
ylim([0 4]);
xlim([-0.5 2]);
title('Selective Attention: Early vs Late (1D + 2D Combined)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
grid on;
box off;

% ---------------------
% Stats
% ---------------------
[h,p,~,stats] = ttest(m(:,1), m(:,2));
disp(['t(',num2str(stats.df),') = ',num2str(stats.tstat),', p = ',num2str(p)]);

disp('Means:');
disp(mean(m,1));

disp('SE:');
disp(std(m,1)/sqrt(size(m,1)));


%% proportion of gaze

timeaxis = main_result{1, 1}.trlinfo(1).TOI;


TOI = [nearest(timeaxis, 0):nearest(timeaxis, 4)];


prop_fix_time_1D = nan(length(settings.subjects), 8, 3); % subjects × trials × [attend, unattend1, unattend2]

for isubject = 1:length(settings.subjects)

    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend = sum(double(main_result{isubject}.gaze_1D.attend{1,1}(idx, TOI)), 2);
        unattend1 = sum(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx, TOI)), 2);
        unattend2 = sum(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx, TOI)), 2);

        total = attend + unattend1 + unattend2;

        % Avoid division by zero
        valid = total > 0;
        attend_prop = nanmean(attend(valid) ./ total(valid));
        unattend1_prop = nanmean(unattend1(valid) ./ total(valid));
        unattend2_prop = nanmean(unattend2(valid) ./ total(valid));

        prop_fix_time_1D(isubject, ichar, :) = [attend_prop, unattend1_prop, unattend2_prop];
    end
end


prop_fix_time_2D = nan(length(settings.subjects), 8, 3); % subjects × trials × [attend, unattend1, unattend2]

for isubject = 1:length(settings.subjects)

    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
    reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    for ichar = 1:8
        idx1 = [trl_info_2_1.trial_nu_within_char] == ichar;
        idx2 = [trl_info_2_2.trial_nu_within_char] == ichar;

        % Containers for fixation times
        attend = [];
        unattend1 = [];
        unattend2 = [];

        % --- First structure (dim1 + 1,2 as irrelevant) ---
        if any(idx1)
            a1 = sum(double(main_result{isubject}.gaze.attend{1,1}(idx1, TOI)), 2);
            u1a = sum(double(main_result{isubject}.gaze.unattend{1,1}(idx1, TOI)), 2);
            u2a = sum(double(main_result{isubject}.gaze.unattend{2,1}(idx1, TOI)), 2);

            attend = [attend; a1];
            unattend1 = [unattend1; u1a];
            unattend2 = [unattend2; u2a];
        end

        % --- Second structure (dim2 + 1,2 as irrelevant) ---
        if any(idx2)
            a2 = sum(double(main_result{isubject}.gaze.attend{1,2}(idx2, TOI)), 2);
            u1b = sum(double(main_result{isubject}.gaze.unattend{1,2}(idx2, TOI)), 2);
            u2b = sum(double(main_result{isubject}.gaze.unattend{2,2}(idx2, TOI)), 2);

            attend = [attend; a2];
            unattend1 = [unattend1; u1b];
            unattend2 = [unattend2; u2b];
        end

        % Now all vectors are same length and safe to use
        total = attend + unattend1 + unattend2;
        valid = total > 0;

        attend_prop = nanmean(attend(valid) ./ total(valid));
        unattend1_prop = nanmean(unattend1(valid) ./ total(valid));
        unattend2_prop = nanmean(unattend2(valid) ./ total(valid));

        prop_fix_time_2D(isubject, ichar, :) = [attend_prop, unattend1_prop, unattend2_prop];
    end
end



% Extract attended and unattended proportions
attend_prop_1D = squeeze(prop_fix_time_1D(:,:,1));
unattend_prop_1D = squeeze(mean(prop_fix_time_1D(:,:,2:3), 3));

attend_prop_2D = squeeze(prop_fix_time_2D(:,:,1));
unattend_prop_2D = squeeze(mean(prop_fix_time_2D(:,:,2:3), 3));

% Combine across 1D and 2D
attend_prop_all = [attend_prop_1D; attend_prop_2D];      % (subjects*2) × trials
unattend_prop_all = [unattend_prop_1D; unattend_prop_2D];

% Compute mean and SEM across all subjects
mean_attend_all = nanmean(attend_prop_all,1);
sem_attend_all = nanstd(attend_prop_all,0,1) ./ sqrt(sum(~isnan(attend_prop_all),1));

mean_unattend_all = nanmean(unattend_prop_all,1);
sem_unattend_all = nanstd(unattend_prop_all,0,1) ./ sqrt(sum(~isnan(unattend_prop_all),1));

% Plot

color1 = settings.colour_scheme_1(7, :);   % 1D trials color
color2 = settings.colour_scheme_1(23, :);  % 2D trials color

figure; hold on;

shadedErrorBar(1:8, mean_attend_all, sem_attend_all, {'LineWidth',2,'markerfacecolor',color1}, 0);
shadedErrorBar(1:8, mean_unattend_all, sem_unattend_all, {'LineWidth',2,'markerfacecolor',color2}, 0);

xlabel('Trial within Context');
ylabel('Proportion Gaze');
ylim([0.1 .8]);
title('Gaze Proportion: Attended vs Unattended (Combined 1D + 2D)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
grid on;
box off;



% --- Compute Selectivity Index (SI) ---
% Higher SI = more selective (more gaze on attended vs unattended)
selectivity_index = attend_prop_all ./ (attend_prop_all + unattend_prop_all);

% Mean and SEM across subjects
mean_SI = nanmean(selectivity_index, 1);
sem_SI = nanstd(selectivity_index, 0, 1) ./ sqrt(sum(~isnan(selectivity_index), 1));

% --- Plot ---
hold on;

shadedErrorBar(1:8, mean_SI, sem_SI, {'-b','LineWidth',2}, 0);

xlabel('Trial within Context');
ylabel('Selectivity Index (Attended / (Attended + Unattended))');
title('Gaze Selectivity Across Trials');

ylim([0.1 1]); % Selectivity Index bounded between 0.5 (random) and 1 (perfect)

set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
grid on;
box off;

% --- Optional: Horizontal line at 0.5 ---
plot(xlim, [0.5 0.5], '--k');


%%



to_plot_1       = [];
to_plot_2       = [];
numel_correct   = [];
numel_incorrect = [];
for isubject = 1:length(settings.subjects)

    to_plot_1_char = [];
    to_plot_2_char = [];
    to_plot_3_char = [];
    to_plot_4_char = [];
    for ichar = 1:8

        idx_correct     = [main_result{isubject}.trlinfo.accuracy] == 1 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;
        idx_incorrect   = [main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;

        numel_correct(isubject,ichar,:)   = sum(idx_correct);
        numel_incorrect(isubject,ichar,:) = sum(idx_incorrect);

        data_baseline = mean(mean([double(main_result{isubject}.gaze_attend(idx_correct,TOI_baseline));double(main_result{isubject}.gaze_attend(idx_incorrect,TOI_baseline));double(main_result{isubject}.gaze_unattend(idx_correct,TOI_baseline));double(main_result{isubject}.gaze_unattend(idx_incorrect,TOI_baseline))]));

        blmat                   = repmat(data_baseline,[1 size(TOI,2)]);

      
        tmp = double(main_result{isubject}.gaze_attend(idx_correct,:));
        tmp(tmp==0)=NaN;
                tmp = tmp-blmat;
        %     tmp(tmp<0)=0;

        to_plot_1_char(ichar,:) = nanmean(tmp);

        tmp = double(main_result{isubject}.gaze_attend(idx_incorrect,:));
        tmp(tmp==0)=NaN;
                tmp = tmp-blmat;
        %     tmp(tmp<0)=0;
        to_plot_2_char(ichar,:) = nanmean(tmp);


        tmp = double(main_result{isubject}.gaze_unattend(idx_correct,:));
                tmp(tmp==0)=NaN;
        tmp = tmp-blmat;


        to_plot_3_char(ichar,:) = nanmean(tmp);


         tmp = double(main_result{isubject}.gaze_unattend(idx_incorrect,:));
                 tmp(tmp==0)=NaN;
         tmp = tmp-blmat;


        to_plot_4_char(ichar,:) = nanmean(tmp);

    end

    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;
    to_plot_3_char(isnan(to_plot_3_char))=0;
    to_plot_4_char(isnan(to_plot_4_char))=0;


    to_plot_1(isubject,:,:) = to_plot_1_char;
    to_plot_2(isubject,:,:) = to_plot_2_char;
    to_plot_3(isubject,:,:) = to_plot_3_char;
    to_plot_4(isubject,:,:) = to_plot_4_char;

end

to_plot_1(isnan(to_plot_1))=0;
to_plot_2(isnan(to_plot_2))=0;
to_plot_3(isnan(to_plot_3))=0;
to_plot_4(isnan(to_plot_4))=0;

% % smooth data
to_plot_1 = smoothdata(to_plot_1,3,'movmean',.2*250);
to_plot_2 = smoothdata(to_plot_2,3,'movmean',.2*250);
to_plot_3 = smoothdata(to_plot_3,3,'movmean',.2*250);
to_plot_4 = smoothdata(to_plot_4,4,'movmean',.2*250);

to_plot_attend = (to_plot_1+to_plot_2)/2;
to_plot_unattend = (to_plot_3+to_plot_4)/2;

figure('units','normalized','outerposition',[0 0 1 1]);
for ichar = 1:8
    subplot(2,4,ichar)

    [a,b,c,d] = ttest(squeeze(to_plot_1(:,ichar,:)),squeeze(to_plot_3(:,ichar,:)));

    a(isnan(a)) = 0;
     m = squeeze(nanmean(squeeze(to_plot_1(:,ichar,:)))-nanmean(squeeze(to_plot_3(:,ichar,:))));
    s = nanstd(squeeze(to_plot_1(:,ichar,:))-squeeze(to_plot_3(:,ichar,:)))./sqrt(size(to_plot_1,1));

    boundedline(timeaxis,m,s,'b','alpha');
    plot(timeaxis,m,'k','linewidth',2);
    hold on

    sigline   = nan(1,numel(timeaxis));
    sigline(logical(a)) = 0;

    plot(timeaxis,sigline,'r','linewidth',4);

    [a,b,c,d] = ttest(squeeze(to_plot_2(:,ichar,:)),squeeze(to_plot_4(:,ichar,:)));

     a(isnan(a)) = 0;

    m = squeeze(nanmean(squeeze(to_plot_2(:,ichar,:)))-nanmean(squeeze(to_plot_4(:,ichar,:))));
    s = nanstd(squeeze(to_plot_2(:,ichar,:))-squeeze(to_plot_4(:,ichar,:)))./sqrt(size(to_plot_1,1));

    boundedline(timeaxis,m,s,'r','alpha');
    plot(timeaxis,m,'k','linewidth',2);
    hold on

    sigline   = nan(1,numel(timeaxis));
    sigline(logical(a)) = 0;

    plot(timeaxis,sigline,'r','linewidth',4);

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('time after second cue onset (s)')
    title(sprintf('gaze within ROI, correct vs incorrect, position %d',ichar))

    ylabel('gaze frequency')
    set(gca,'TickDir','out')

%     ylim([-.5 .5])
    vline(2.5)
    vline(0)
   
    xlim([-.5 4])



end


figure('units','normalized','outerposition',[0 0 1 1]);
for ichar = 1:8
    subplot(2,4,ichar)

    [a,b,c,d] = ttest(squeeze(to_plot_attend(:,ichar,:)),squeeze(to_plot_unattend(:,ichar,:)));

    a(isnan(a)) = 0;
     m = squeeze(nanmean(squeeze(to_plot_attend(:,ichar,:)))-nanmean(squeeze(to_plot_unattend(:,ichar,:))));
    s = nanstd(squeeze(to_plot_attend(:,ichar,:))-squeeze(to_plot_unattend(:,ichar,:)))./sqrt(size(to_plot_attend,1));

    boundedline(timeaxis,m,s,'b','alpha');
    plot(timeaxis,m,'k','linewidth',2);
    hold on

    sigline   = nan(1,numel(timeaxis));
    sigline(logical(a)) = 0;

    plot(timeaxis,sigline,'r','linewidth',4);

    

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('time after second cue onset (s)')
    title(sprintf('gaze within ROI, relevant vs irrelevant dims, position %d',ichar))

    ylabel('gaze frequency')
    set(gca,'TickDir','out')

%     ylim([-.5 .5])
    vline(2.5)
    vline(0)
   
    xlim([-.5 4])



end









figure('units','normalized','outerposition',[0 0 1 1]);
m = [];
for ichar = 1:8

    m(:,ichar) = squeeze(nanmean(squeeze(to_plot_1(:,ichar,:)),2)-nanmean(squeeze(to_plot_2(:,ichar,:)),2));


end


settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_1 = settings.colour_scheme_1;


N = 47;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


% 1st trial

scatterincorrect = scatter(.3, m(:,1), 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 2nd trial

scattercorrect = scatter(1.2, m(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;


% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 3rd trial

scattercorrect = scatter(2.1, m(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;



% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 4th trial

scattercorrect = scatter(3, m(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 5th trial

scattercorrect = scatter(3.9, m(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 6th trial

scattercorrect = scatter(4.8, m(:,6), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,6));
fill(4.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 7th trial

scattercorrect = scatter(5.7, m(:,7), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,7));
fill(5.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)




% 8th trial

scattercorrect = scatter(6.6, m(:,8), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,8));
fill(6.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on;



glm_fit = [];
yfit = [];

for isubject = 1:size(m,1)
    x = [m(isubject,1),1;m(isubject,2),2;m(isubject,3),3;m(isubject,3),4;m(isubject,1),4;m(isubject,5),5;m(isubject,6),6;m(isubject,7),7;m(isubject,8),8];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5,6,7,8]);
end


hold on
ax = line([0.3 6.6],[nanmean(yfit(:,1)) nanmean(yfit(:,8))],'LineWidth',5);
ax.Color = color1;



[a,b,c,d] = ttest(m,0)
%% STATS


correct_incorrect = {};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{1}.label                      = {'Channels'};
    correct_incorrect{1}.time                       = timeaxis;

    correct_incorrect{1}.individual(isubject,1,:)   = squeeze(mean(to_plot_1(isubject,1:4,:),2));
    correct_incorrect{1}.dimord                     = 'subj_chan_time';

end
correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{2}.individual(isubject,1,:)           = squeeze(mean(to_plot_2(isubject,1:4,:),2));

end


cfg                     = [];
cfg.latency             = [timeaxis(1) timeaxis(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual-correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));

figure;
boundedline(timeaxis,m,s,'k');
plot(timeaxis,m,'k','linewidth',2);
hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = 0;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('time in trial (s)')
ylabel('z-scored gaze difference')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(0)

xlim([cfg.latency(1), cfg.latency(end)])

%% relate to RT
RT_correct      = [];
RT_incorrect    = [];
for isubject = 1:numel(settings.subjects)
    idx_correct = [main_result{1,isubject}.trlinfo.accuracy]==1;
    RT_tmp = [main_result{1,isubject}.trlinfo.reaction_time];
    RT_correct(isubject,:) = mean(RT_tmp(idx_correct));
    idx_incorrect = [main_result{1,isubject}.trlinfo.accuracy]==0;
    RT_incorrect(isubject,:) = mean(RT_tmp(idx_incorrect));
end

prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    stats_time = nearest(timeaxis,cfg.latency(1)):nearest(timeaxis,cfg.latency(2));

    d = squeeze(correct_incorrect{1, 1}.individual);

    sigline   = nan(1,numel(timeaxis));
    %             sigline(stats_time(Fieldtripstats.mask(COI,:)==1)) = 0;
    sigline(TOI) = 0;

    RT = RT_correct;

    gaze_change = mean(d(:,sigline==0),2);

    figure;
    scatter(RT, gaze_change, 'filled', 'MarkerFaceColor', '#0072BD');
    xlabel('RT', 'FontSize', 12);
    ylabel('Similarity difference', 'FontSize', 12);
    title('Correlation', 'FontSize', 14);
    grid on;
    box on;
    hold on;

    % Fit a linear regression line
    p = polyfit(RT, gaze_change, 1);
    f = polyval(p, RT);
    plot(RT, f, 'r-', 'LineWidth', 1.5);


    % Add legend
    legend('Data', 'Linear Fit', 'Location', 'best');

    % Customize the plot appearance
    set(gca, 'FontSize', 10);  % Set font size for axis labels
    set(gcf, 'Color', 'w');    % Set background color of the figure to white


    % Can see that subject 6 is off the radar a bit.

    yfit = polyval(p, RT);
    yresid = gaze_change - yfit;
    SSresid = sum(yresid.^2);
    SStotal = (length(gaze_change)-1) * var(gaze_change);
    rsq = 1 - SSresid/SStotal;
    disp(['R-squared: ', num2str(rsq)]);

    % Since we don't see R-Squares that are close to 1, there is probably not a
    % linear relationship, so I will go for a non-linear method such as
    % Spearman.

    [rho_rt_dim, p_rt_dim] = corr(RT,gaze_change, 'type', 'Spearman');

    rho(icluster,:) = rho_rt_dim;
    p_value(icluster,:) = p_rt_dim;
end



%% plot second trial, conditioned on the first being correct or incorrect (inference trial, see Courellis et al., 2024 Nature)

timeaxis = main_result{1, 1}.trlinfo(1).TOI;

TOI = nearest(timeaxis,-1):nearest(timeaxis,4);

TOI_baseline = nearest(timeaxis,-1):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);


to_plot_1                   = [];
to_plot_2                   = [];
reaction_times_correct      = [];
reaction_times_incorrect    = [];
numel_correct               = [];
numel_incorrect             = [];
for isubject = 1:length(settings.subjects)

    to_plot_1_char = [];
    to_plot_2_char = [];
    ichar = 2;

    idx_incorrect_first_sec             = find([main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar-1);


    % now find the next trial and see whether that was correct. If previous
    % was incorrect, this is an inference trial, showing that participants
    % knew they needed to switch dimensions.

    acc_vector = [main_result{isubject}.trlinfo.accuracy];

    idx_inference = find(acc_vector(idx_incorrect_first_sec+1) == 1);

    idx_inference = idx_incorrect_first_sec(idx_inference)+1; % these are the trials where they did an error on the first and correct on second.


    idx_no_inference = find(acc_vector(idx_incorrect_first_sec+1) == 0);

    idx_no_inference = idx_incorrect_first_sec(idx_no_inference)+1; % these are the trials where they did an error on the first and on the second.

    % find RT for inference trials
    RT_tmp                                  = [main_result{1,isubject}.trlinfo.reaction_time];
    reaction_times_correct(isubject,:)      = mean(RT_tmp(idx_inference));
    reaction_times_incorrect(isubject,:)    = mean(RT_tmp(idx_no_inference));

    % count number of trials
    numel_correct(isubject,:)   = numel(idx_inference);
    numel_incorrect(isubject,:) = numel(idx_no_inference);

    data_baseline = mean(mean([double(main_result{isubject}.gaze_attend(idx_inference,TOI_baseline));double(main_result{isubject}.gaze_attend(idx_no_inference,TOI_baseline))]));

    blmat                   = repmat(data_baseline,[1 size(TOI,2)]);

    tmp = double(main_result{isubject}.gaze_attend(idx_inference,:));
    tmp(tmp==0)=NaN;
    tmp = tmp-blmat;
%         tmp(tmp<0)=0;

    to_plot_1_char = nanmean(tmp);

    tmp = double(main_result{isubject}.gaze_attend(idx_no_inference,:));
    tmp(tmp==0)=NaN;
    tmp = tmp-blmat;
%         tmp(tmp<0)=0;
    to_plot_2_char = nanmean(tmp);


    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;
% 

%  mean_z_score    = mean([to_plot_1_char;to_plot_2_char]);
%         std_z_score     = std([to_plot_1_char;to_plot_2_char]);
%     
%         to_plot_1_char = (to_plot_1_char-mean_z_score)./std_z_score;
%         to_plot_2_char = (to_plot_2_char-mean_z_score)./std_z_score;
%        

    to_plot_1(isubject,1,:) = to_plot_1_char;
    to_plot_2(isubject,1,:) = to_plot_2_char;

end

% take out participants where there was no trials in either

% idx_take_out = numel_correct == 0 | numel_incorrect == 0;
%
% to_plot_1(idx_take_out,:,:) = [];
% to_plot_2(idx_take_out,:,:) = [];

% % smooth data
to_plot_1 = smoothdata(to_plot_1,3,'movmean',.2*250);
to_plot_2 = smoothdata(to_plot_2,3,'movmean',.2*250);

% mean_z_score    = mean([to_plot_1;to_plot_2]);
% std_z_score     = std([to_plot_1;to_plot_2]);
% 
% for isubject = 1:length(settings.subjects)
% to_plot_1(isubject,1,:) = (squeeze(to_plot_1(isubject,:,:))-squeeze(mean_z_score))./(squeeze(std_z_score));
% to_plot_2(isubject,1,:) = (squeeze(to_plot_2(isubject,:,:))-squeeze(mean_z_score))./(squeeze(std_z_score));
% end

[a,b,c,d] = ttest(squeeze(to_plot_1(:,1,:)),squeeze(to_plot_2(:,1,:)));

m = nanmean(squeeze(to_plot_1(:,1,:)));
s = (nanstd(squeeze(to_plot_1(:,1,:))))./sqrt(size(to_plot_1,1));

boundedline(timeaxis,m,s,'k');
plot(timeaxis,m,'k','linewidth',2);
hold on
%
m = nanmean(squeeze(to_plot_2(:,1,:)));
s = nanstd(squeeze(to_plot_2(:,1,:)))./sqrt(size(to_plot_1,1));

boundedline(timeaxis,m,s,'b');
plot(timeaxis,m,'k','linewidth',2);
hold on

sigline   = nan(1,numel(timeaxis));
sigline(logical(a)) = 0;

plot(timeaxis,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('time after cue onset (s)')
title('gaze within ROI, correct vs incorrect when making inference in second trial')

ylabel('gaze frequency')
set(gca,'TickDir','out')

ylim([-.2 .3])
xlim([-.5 4])
vline(2.5)
vline(0)
hline(0)


%% stats


correct_incorrect = {};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{1}.label                      = {'Channels'};
    correct_incorrect{1}.time                       = timeaxis;

    correct_incorrect{1}.individual(isubject,1,:)   = squeeze(to_plot_1(isubject,:,:));
    correct_incorrect{1}.dimord                     = 'subj_chan_time';

end
correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{2}.individual(isubject,1,:)           = squeeze(to_plot_2(isubject,:,:));

end


cfg                     = [];
cfg.latency             = [timeaxis(1) timeaxis(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual-correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));

figure;
boundedline(timeaxis,m,s,'k');
plot(timeaxis,m,'k','linewidth',2);
hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = 0;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('time in trial (s)')
ylabel('gaze difference')
set(gca,'TickDir','out')

axis tight
vline(0)
vline(2.5)
hline(0)

xlim([cfg.latency(1), cfg.latency(end)])


%% correlate with RT

prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));
p_value = [];
rho = [];
for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    stats_time = nearest(timeaxis,cfg.latency(1)):nearest(timeaxis,cfg.latency(2));

    d = squeeze(correct_incorrect{1, 1}.individual);

    sigline   = nan(1,numel(timeaxis));
    %             sigline(stats_time(Fieldtripstats.mask(COI,:)==1)) = 0;
    sigline(TOI) = 0;

    RT = reaction_times_correct;

    gaze_change = mean(d(:,sigline==0),2);

    figure;
    scatter(RT, gaze_change, 'filled', 'MarkerFaceColor', '#0072BD');
    xlabel('RT', 'FontSize', 12);
    ylabel('Gaze difference', 'FontSize', 12);
    title('Correlation', 'FontSize', 14);
    grid on;
    box on;
    hold on;

    % Fit a linear regression line
    p = polyfit(RT, gaze_change, 1);
    f = polyval(p, RT);
    plot(RT, f, 'r-', 'LineWidth', 1.5);


    % Add legend
    legend('Data', 'Linear Fit', 'Location', 'best');

    % Customize the plot appearance
    set(gca, 'FontSize', 10);  % Set font size for axis labels
    set(gcf, 'Color', 'w');    % Set background color of the figure to white


    yfit = polyval(p, RT);
    yresid = gaze_change - yfit;
    SSresid = sum(yresid.^2);
    SStotal = (length(gaze_change)-1) * var(gaze_change);
    rsq = 1 - SSresid/SStotal;
    disp(['R-squared: ', num2str(rsq)]);

    % Since we don't see R-Squares that are close to 1, there is probably not a
    % linear relationship, so I will go for a non-linear method such as
    % Spearman.

    [rho_rt_dim, p_rt_dim] = corr(RT,gaze_change, 'type', 'Spearman');

    rho(icluster,:) = rho_rt_dim;
    p_value(icluster,:) = p_rt_dim;
end


%% Entropy


timeaxis = main_result{1, 1}.trlinfo(1).TOI;

TOI = nearest(timeaxis,-1):nearest(timeaxis,4);

TOI_baseline = nearest(timeaxis,-.2):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);

to_plot_1       = [];
to_plot_2       = [];
numel_correct   = [];
numel_incorrect = [];
for isubject = 1:length(settings.subjects)

    to_plot_1_char = [];
    to_plot_2_char = [];
    for ichar = 1:8

        idx_correct     = [main_result{isubject}.trlinfo.accuracy] == 1 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;
        idx_incorrect   = [main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;

        numel_correct(isubject,ichar,:)   = sum(idx_correct);
        numel_incorrect(isubject,ichar,:) = sum(idx_incorrect);

        data_baseline = mean(mean([double(main_result{isubject}.gaze(idx_correct,TOI_baseline));double(main_result{isubject}.gaze(idx_incorrect,TOI_baseline))]));

        tmp = double(main_result{isubject}.gaze(idx_correct,:));
        %         tmp(tmp==0)=NaN;
        %         tmp = nanmean(tmp);

        p_ones = sum(tmp == 1) / length(tmp);
        p_zeros = sum(tmp == 0) / length(tmp);

        prob_dist = [p_zeros, p_ones];

        entropy_value = (-sum(prob_dist(prob_dist>0) .* log2(prob_dist(prob_dist>0))))/size(tmp,1);

        to_plot_1_char(ichar,:) = entropy_value;

        tmp = double(main_result{isubject}.gaze(idx_incorrect,:));
        %          tmp(tmp==0)=NaN;
        %         tmp = nanmean(tmp);

        p_ones = sum(tmp == 1) / length(tmp);
        p_zeros = sum(tmp == 0) / length(tmp);

        prob_dist = [p_zeros, p_ones];

        entropy_value = (-sum(prob_dist(prob_dist>0) .* log2(prob_dist(prob_dist>0))))/size(tmp,1);

        to_plot_2_char(ichar,:) = entropy_value;
    end

    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;

    to_plot_1(isubject,:,:) = to_plot_1_char;
    to_plot_2(isubject,:,:) = to_plot_2_char;

end

to_plot_1(isnan(to_plot_1))=0;
to_plot_2(isnan(to_plot_2))=0;



hold on
ax = line([nanmean(yfit(:,5)) nanmean(yfit(:,1))],[0 range(4)-1],'LineWidth',5);
ax.Color = settings.colour_scheme_1(10,:);



N = 47;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


scattercorrect = scatter(.3,  to_plot_1(:,1), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(.3, to_plot_2(:,1), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



hold on
scattercorrect = scatter(1.2,  to_plot_1(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(1.2, to_plot_2(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)




hold on
scattercorrect = scatter(2.1,  to_plot_1(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(2.1, to_plot_2(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on
scattercorrect = scatter(3,  to_plot_1(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(3, to_plot_2(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



hold on
scattercorrect = scatter(3.9,  to_plot_1(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(3.9, to_plot_2(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


color1 = settings.colour_scheme_1(12, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(18, :); % Should also be a 1x3 vector

for i = 1:N
    hold on;



    line([.3 1.2], [to_plot_1(:,1), to_plot_1(:,2)], 'Color', color2);
    line([1.2 2.1], [to_plot_1(:,2), to_plot_1(:,3)], 'Color', color2);
    line([2.1 3], [to_plot_1(:,3), to_plot_1(:,4)], 'Color', color2);
    line([3 3.9], [to_plot_1(:,4), to_plot_1(:,5)], 'Color', color2);




    line([.3 1.2], [to_plot_2(:,1), to_plot_2(:,2)], 'Color', color1);
    line([1.2 2.1], [to_plot_2(:,2), to_plot_2(:,3)], 'Color', color1);
    line([2.1 3], [to_plot_2(:,3), to_plot_2(:,4)], 'Color', color1);
    line([3 3.9], [to_plot_2(:,4), to_plot_2(:,5)], 'Color', color1);
end



hold on
set(gca,'TickDir','out')
set(gca,'FontSize',20)
range=axis;


% yticks([.3 10 30 50 70 90 110 130])
% xticklabels({'fifth', 'fourth', 'third', 'second', 'first'})
% xlabel('position within a character')


glm_fit = [];
yfit = [];

for isubject = 1:size(to_plot_1,1)
    x = [to_plot_1(isubject,1),1;to_plot_1(isubject,2),2;to_plot_1(isubject,3),3;to_plot_1(isubject,4),4;to_plot_1(isubject,5),5];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5]);
end

hold on
ax = line([0.3 3.9],[nanmean(yfit(:,1)) nanmean(yfit(:,5))],'LineWidth',5);
ax.Color = settings.colour_scheme_1(28,:);


glm_fit = [];
yfit = [];

for isubject = 1:size(to_plot_1,1)
    x = [to_plot_2(isubject,1),1;to_plot_2(isubject,2),2;to_plot_2(isubject,3),3;to_plot_2(isubject,4),4;to_plot_2(isubject,5),5];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5]);
end

hold on
ax = line([0.3 3.9],[nanmean(yfit(:,1)) nanmean(yfit(:,5))],'LineWidth',5);
ax.Color = settings.colour_scheme_1(4,:);

axis tight






%% Analyse fixations


% heatmap of fixations instead
hheatmap_fix = zeros(main_result{1, 1}.trlinfo(1).coordinates.wRect(3), main_result{1, 1}.trlinfo(1).coordinates.wRect(4),size(main_result{1, 1}.fix_x,2));

TOI = nearest(main_result{1, 1}.trlinfo(1).TOI, -1):nearest(main_result{1, 1}.trlinfo(1).TOI, 4);
TOI_new = main_result{1, 1}.trlinfo(1).TOI(TOI);

for isubject = 1:length(settings.subjects)

    RT                      = [main_result{1, isubject}.trlinfo.reaction_time];
    idx_time = [];
    for irow = 1:size(RT,2)
        idx_time(irow,:)                = main_result{1, isubject}.fix_on(irow,:) < RT(irow);
    end

    matrix_to_plot          = [];
    matrix_to_plot          = main_result{1, isubject};
    trlinfo                 = main_result{1, isubject}.trlinfo;
    idx_correct             = [trlinfo.accuracy]==1;
    x_pos                   = matrix_to_plot.fix_x;
    y_pos                   = matrix_to_plot.fix_y;
    x_pos(~idx_time)        = NaN;
    y_pos(~idx_time)        = NaN;
    x_pos                   = x_pos(idx_correct,:);
    y_pos                   = y_pos(idx_correct,:);


    numel_corr(isubject,:)  = sum(idx_correct);

    for irow = 1:size(x_pos,1)

        for itime = 1:size(x_pos,2)
            if (~isnan(x_pos(irow,itime)) && ~isnan(y_pos(irow,itime)))
                hheatmap_fix(x_pos(irow,itime),y_pos(irow,itime),itime) = hheatmap_fix(x_pos(irow,itime),y_pos(irow,itime),itime)+1;
            end
        end
    end

end
hheatmap_fix(hheatmap_fix==0)=NaN;

hheatmap_fix = squeeze(nanmean(hheatmap_fix,3));

hheatmap_fix(isnan(hheatmap_fix))=0;

hheatmap_fix = imgaussfilt(hheatmap_fix,1);

% Create figure
figure1 = figure('Renderer', 'painters', 'Position', [0, 0, main_result{1, 1}.trlinfo(1).coordinates.wRect(3)-1, main_result{1, 1}.trlinfo(1).coordinates.wRect(4)-1]);
hold on;

image_file_1 = '1_5_5.png';
transferimginfo = imfinfo(image_file_1);
[image_file_1, ~, alpha] = imread(image_file_1);
%     image_file_1 = imresize(image_file_1, [512 640]);  % Reduce size of image
image_file_1 = rgb2gray(image_file_1);
image_file_1 = imresize(image_file_1,[800 960]);

% Get the size of the resized image
[image_height, image_width] = size(image_file_1);

% Define the size of the matrix
matrix_height = 1024;
matrix_width = 1280;

% Calculate the top-left corner position to center the image
top_left_y = floor((matrix_height - image_height) / 2) + 1;
top_left_x = floor((matrix_width - image_width) / 2) + 1;

% Create a matrix of zeros with the size of 1280x1024
centered_matrix = zeros(matrix_height, matrix_width);

% Insert the image into the center of the matrix
centered_matrix(top_left_y:top_left_y+image_height-1, top_left_x:top_left_x+image_width-1) = image_file_1;

ax1 = axes('Parent',figure1);
ax2 = axes('Parent',figure1);

set(ax1,'Visible','off');
set(ax2,'Visible','off');

I = imshow(fliplr(rot90(hheatmap_fix,3)),'Parent',ax2);

set(I,'AlphaData', .5); % Set transparency

overlayColor = [1 0 0]; % RGB values for red

II = imshow(centered_matrix,'Parent',ax1,'Colormap',hot);

set(II,'AlphaData',.5);

%which is the attended dimension (1 == window, 2 == rear wing, 3 == wheels


title('all participants fixation')



%%

% Initialise fixation heatmaps for each attended dimension
w = main_result{1, 1}.trlinfo(1).coordinates.wRect(3);
h = main_result{1, 1}.trlinfo(1).coordinates.wRect(4);
ntime = size(main_result{1, 1}.fix_x,2);

hheatmap_fix_dim1 = zeros(w, h, ntime);
hheatmap_fix_dim2 = zeros(w, h, ntime);
hheatmap_fix_dim3 = zeros(w, h, ntime);

TOI = nearest(main_result{1, 1}.trlinfo(1).TOI, -1):nearest(main_result{1, 1}.trlinfo(1).TOI, 4);
TOI_new = main_result{1, 1}.trlinfo(1).TOI(TOI);

for isubject = 1:length(settings.subjects)

    matrix_to_plot = main_result{isubject};
    trlinfo = matrix_to_plot.trlinfo;
    RT = [trlinfo.reaction_time];

    % Trial filtering
    idx_correct = [trlinfo.accuracy] == 1;
    trlinfo = trlinfo(idx_correct);
    x_pos = matrix_to_plot.fix_x(idx_correct,:);
    y_pos = matrix_to_plot.fix_y(idx_correct,:);
    RT = RT(idx_correct);

    attend_dim = [trlinfo.digits];
    this_dim = attend_dim{1,1};

    % Timepoint filtering
    idx_time = false(size(main_result{1, isubject}.fix_on));
    for irow = 1:numel(RT)
        fix_on_row = main_result{1, isubject}.fix_on(irow,:);
        idx_time(irow,:) = (fix_on_row < RT(irow)) & (fix_on_row >= 0);
    end

    idx_time = idx_time(idx_correct);
    x_pos(~idx_time) = NaN;
    y_pos(~idx_time) = NaN;

    % Accumulate fixation heatmaps by attended dimension
    for irow = 1:size(x_pos,1)
       
        for itime = 1:size(x_pos,2)
            x = x_pos(irow,itime);
            y = y_pos(irow,itime);
            if ~isnan(x) && ~isnan(y)
                switch this_dim
                    case 1
                        hheatmap_fix_dim1(x,y,itime) = hheatmap_fix_dim1(x,y,itime) + 1;
                    case 2
                        hheatmap_fix_dim2(x,y,itime) = hheatmap_fix_dim2(x,y,itime) + 1;
                    case 3
                        hheatmap_fix_dim3(x,y,itime) = hheatmap_fix_dim3(x,y,itime) + 1;
                end
            end
        end
    end
end

% Process and smooth each heatmap
heatmaps = {hheatmap_fix_dim1, hheatmap_fix_dim2, hheatmap_fix_dim3};
labels = {'Wheelse (Dim 1)', 'Rear Wing (Dim 2)', 'Window (Dim 3)'};

for d = 1:3
    h = heatmaps{d};
    h(h == 0) = NaN;
    h_mean = squeeze(nanmean(h,3));
    h_mean(isnan(h_mean))=0;
    h_mean = imgaussfilt(h_mean,1);
    h_mean(isnan(h_mean)) = 0;
    h_mean = imgaussfilt(h_mean,0.5);

    % Load background image and prepare canvas
    image_file_1 = '1_5_5.png';
    [img, ~, ~] = imread(image_file_1);
    img = rgb2gray(img);
    img = imresize(img, [1024, 1280]);
    centered_img = zeros(1024, 1280);
    centered_img(1:size(img,1), 1:size(img,2)) = img;

    % Create figure
    figure('Renderer', 'painters', 'Position', [0, 0, 1280, 1024]);
    hold on;

    ax1 = axes;
    ax2 = axes;

    set(ax1, 'Visible', 'off');
    set(ax2, 'Visible', 'off');

    % Overlay heatmap
    I = imshow(fliplr(rot90(h_mean,3)), 'Parent', ax2);
    set(I, 'AlphaData', 0.5);

    % Overlay background image
    II = imshow(centered_img, 'Parent', ax1);
    set(II, 'AlphaData', 0.5);

    title(['Fixation Heatmap - ' labels{d}]);
end


%% gaze position

% Initialise heatmaps for each attended dimension
hheatmap_fix_dim1 = zeros(1280, 1024, size(main_result{1, 1}.posX, 2));
hheatmap_fix_dim2 = zeros(1280, 1024, size(main_result{1, 1}.posX, 2));
hheatmap_fix_dim3 = zeros(1280, 1024, size(main_result{1, 1}.posX, 2));

TOI = nearest(main_result{1, 1}.trlinfo(1).TOI, -1):nearest(main_result{1, 1}.trlinfo(1).TOI, 4);
TOI_new = main_result{1, 1}.trlinfo(1).TOI(TOI);

for isubject = 1:length(settings.subjects)

    RT = [main_result{isubject}.trlinfo.reaction_time];
    idx_time = false(numel(RT), numel(TOI_new));
    for irow = 1:numel(RT)
        idx_time(irow,:) = TOI_new < RT(irow) + 2.5 & TOI_new > 0;
    end

    matrix_to_plot = main_result{isubject};
    trlinfo = matrix_to_plot.trlinfo;
    x_pos = matrix_to_plot.posX;
    y_pos = matrix_to_plot.posY;
    x_pos(~idx_time) = NaN;
    y_pos(~idx_time) = NaN;

    % Only 1D correct trials
    idx_dim = [trlinfo.dimensions] == 1;
    trlinfo = trlinfo(idx_dim);
    x_pos = x_pos(idx_dim,:);
    y_pos = y_pos(idx_dim,:);
    idx_correct = [trlinfo.accuracy] == 1;

    x_pos = x_pos(idx_correct,:);
    y_pos = y_pos(idx_correct,:);
    trlinfo = trlinfo(idx_correct);

   attend_dim = [trlinfo.digits];
   att_dim = attend_dim{1,1};

    for irow = 1:size(x_pos,1)
        

        for k = 1:length(attended_dims)
           
            for itime = 1:size(x_pos,2)
                x = x_pos(irow,itime);
                y = y_pos(irow,itime);
                if ~isnan(x) && ~isnan(y)
                    switch att_dim
                        case 1
                            hheatmap_fix_dim1(x,y,itime) = hheatmap_fix_dim1(x,y,itime) + 1;
                        case 2
                            hheatmap_fix_dim2(x,y,itime) = hheatmap_fix_dim2(x,y,itime) + 1;
                        case 3
                            hheatmap_fix_dim3(x,y,itime) = hheatmap_fix_dim3(x,y,itime) + 1;
                    end
                end
            end
        end
    end
end

% Process and smooth each heatmap
heatmaps = {hheatmap_fix_dim1, hheatmap_fix_dim2, hheatmap_fix_dim3};
labels = {'Wheelse (Dim 1)', 'Rear Wing (Dim 2)', 'Window (Dim 3)'};

for d = 1:3
    h = heatmaps{d};
    h(h == 0) = NaN;
    h_mean = squeeze(nanmean(h,3));
    h_mean = imgaussfilt(h_mean,1);
    h_mean(isnan(h_mean)) = 0;
    h_mean = imgaussfilt(h_mean,0.5);

    % Load background image and prepare canvas
    image_file_1 = '1_5_5.png';
    [img, ~, ~] = imread(image_file_1);
    img = rgb2gray(img);
    img = imresize(img, [1024, 1280]);
    centered_img = zeros(1024, 1280);
    centered_img(1:size(img,1), 1:size(img,2)) = img;

    % Create figure
    figure('Renderer', 'painters', 'Position', [0, 0, 1280, 1024]);
    hold on;

    ax1 = axes;
    ax2 = axes;

    set(ax1, 'Visible', 'off');
    set(ax2, 'Visible', 'off');

    % Overlay heatmap
    I = imshow(fliplr(rot90(h_mean,3)), 'Parent', ax2);
    set(I, 'AlphaData', 0.5);

    % Overlay background image
    II = imshow(centered_img, 'Parent', ax1);
    set(II, 'AlphaData', 0.5);

    title(['Fixation Heatmap - ' labels{d}]);
end


%% correct minus incorrect 

% Initialise separate heatmaps for correct and incorrect fixations per dimension
h_correct = {zeros(1280, 1024, size(main_result{1, 1}.posX, 2)), ... % dim1
             zeros(1280, 1024, size(main_result{1, 1}.posX, 2)), ... % dim2
             zeros(1280, 1024, size(main_result{1, 1}.posX, 2))};     % dim3

h_incorrect = h_correct;

TOI = nearest(main_result{1, 1}.trlinfo(1).TOI, -1):nearest(main_result{1, 1}.trlinfo(1).TOI, 4);
TOI_new = main_result{1, 1}.trlinfo(1).TOI(TOI);

for isubject = 1:length(settings.subjects)

    RT = [main_result{isubject}.trlinfo.reaction_time];
    idx_time = false(numel(RT), numel(TOI_new));
    for irow = 1:numel(RT)
        idx_time(irow,:) = TOI_new < RT(irow) + 2.5 & TOI_new > 0;
    end

    matrix_to_plot = main_result{isubject};
    trlinfo = matrix_to_plot.trlinfo;
    x_pos = matrix_to_plot.posX;
    y_pos = matrix_to_plot.posY;
    x_pos(~idx_time) = NaN;
    y_pos(~idx_time) = NaN;

    idx_dim = [trlinfo.dimensions] == 1;
    trlinfo = trlinfo(idx_dim);
    x_pos = x_pos(idx_dim,:);
    y_pos = y_pos(idx_dim,:);

    attend_dim = [trlinfo.digits];
   att_dim = attend_dim{1,1};


    for irow = 1:size(x_pos,1)
        is_correct = trlinfo(irow).accuracy == 1;

        for itime = 1:size(x_pos,2)
            x = x_pos(irow,itime);
            y = y_pos(irow,itime);
            if ~isnan(x) && ~isnan(y) && att_dim >= 1 && att_dim <= 3
                if is_correct
                    h_correct{att_dim}(x,y,itime) = h_correct{att_dim}(x,y,itime) + 1;
                else
                    h_incorrect{att_dim}(x,y,itime) = h_incorrect{att_dim}(x,y,itime) + 1;
                end
            end
        end
    end
end

% Compute and plot difference heatmaps
labels = {'Wheels (Dim 1)', 'Rear Wing (Dim 2)', 'Window (Dim 3)'};

for d = 1:3
    h_diff = h_correct{d} - h_incorrect{d};
    h_diff(h_diff == 0) = NaN;
    h_mean = squeeze(nanmean(h_diff,3));
    h_mean = imgaussfilt(h_mean,1);
    h_mean(isnan(h_mean)) = 0;
    h_mean = imgaussfilt(h_mean,0.5);

    % Load and centre image
    image_file_1 = '1_5_5.png';
    [img, ~, ~] = imread(image_file_1);
    img = rgb2gray(img);
    img = imresize(img, [1024, 1280]);
    centered_img = zeros(1024, 1280);
    centered_img(1:size(img,1), 1:size(img,2)) = img;

    % Plot
    figure('Renderer', 'painters', 'Position', [0, 0, 1280, 1024]); hold on;
    ax1 = axes; ax2 = axes;
    set(ax1, 'Visible', 'off');
    set(ax2, 'Visible', 'off');

    I = imshow(fliplr(rot90(h_mean,3)), 'Parent', ax2);
    set(I, 'AlphaData', 0.5);

    II = imshow(centered_img, 'Parent', ax1);
    set(II, 'AlphaData', 0.5);

    title(['Fixation Heatmap Difference (Correct - Incorrect) - ' labels{d}]);
end

