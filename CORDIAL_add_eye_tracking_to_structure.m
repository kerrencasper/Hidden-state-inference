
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

sca;
close all;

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


whichScreen = max(Screen('Screens'));
Screen('Preference', 'SkipSyncTests', 1);

if settings.twelveeighty == 1
    [coordinates.wPtr, coordinates.wRect]  = Screen( 'OpenWindow', whichScreen, [], [0 0 1280 1024]);
else
    [coordinates.wPtr, coordinates.wRect]  = Screen( 'OpenWindow', whichScreen, [], [0 0 1920 1080]);
end

Screen('BlendFunction', coordinates.wPtr, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
Priority(MaxPriority(coordinates.wPtr));
Priority(1);

% For showing pictures
coordinates.yCenter1 = coordinates.wRect(4)*0.4;
coordinates.yCenter2 = coordinates.wRect(4)*0.5;
coordinates.yCenter3 = coordinates.wRect(4)*0.6;
coordinates.yCenter4 = coordinates.wRect(4)*0.7;

% The rectangle at encoding and retrieval
coordinates.screenWidth     = coordinates.wRect(3);
coordinates.screenHeight    = coordinates.wRect(4);
coordinates.screenCenterX   = coordinates.screenWidth/2;
coordinates.screenCenterY   = coordinates.screenHeight/2;


coordinates.rect_1      = [0,0,coordinates.wRect(3)/1.75,coordinates.wRect(4)/1.6];
coordinates.newRect_1   = CenterRectOnPoint(coordinates.rect_1, coordinates.screenCenterX/1.8,coordinates.screenCenterY);
coordinates.rect_2      = [0,0,coordinates.wRect(3)/1.75,coordinates.wRect(4)/1.6];
coordinates.newRect_2   = CenterRectOnPoint(coordinates.rect_2, coordinates.screenCenterX*1.3,coordinates.screenCenterY);


my_rect.Width   = coordinates.wRect(3);
my_rect.Height  = coordinates.wRect(4);
my_rect.Left    = coordinates.screenCenterX - my_rect.Width/2;
my_rect.Top     = coordinates.screenCenterY - my_rect.Height/2;
my_rect.Right   = my_rect.Left + my_rect.Width;
my_rect.Bottom  = my_rect.Top + my_rect.Height;
my_rect.myRect  = [my_rect.Left, my_rect.Top, my_rect.Right, my_rect.Bottom];
my_rect.scale   = coordinates.screenHeight/1024;  % make pics smaller for the small window


image_file_1              = '1_5_5.png';
transferimginfo         = imfinfo(image_file_1);
[image_file_1, ~, alpha]= imread(image_file_1);
image_file_1(:, :, 4)   = alpha;

image_texture             = Screen('MakeTexture', coordinates.wPtr, image_file_1);

% Show image
Screen('DrawTexture', coordinates.wPtr, image_texture);

% create areas of interest

% rear wing

% x1 y1 x2 y2 (0, 0, 1280, 1024), starting from top left corner
if settings.twelveeighty == 1
    settings.rear_wing_rectangle = [350 340 450 520]; %x1 = 350, y1 = 340, x2 = 450, y2 = 520
    settings.window_rectangle    = [470 400 830 490];
    settings.wheel_back          = [385 540 500 690];
    settings.wheel_front         = [845 540 960 690];
else
    settings.rear_wing_rectangle = [670 360 770 540];
    settings.window_rectangle    = [790 420 1150 510];
    settings.wheel_back          = [710 570 820 720];
    settings.wheel_front         = [1165 570 1280 720];
end

Screen('FrameRect', coordinates.wPtr, [0 0 0],settings.rear_wing_rectangle)
Screen('FrameRect', coordinates.wPtr, [0 0 0],settings.window_rectangle)
Screen('FrameRect', coordinates.wPtr, [0 0 0],settings.wheel_back)
Screen('FrameRect', coordinates.wPtr, [0 0 0],settings.wheel_front)
Screen('Flip', coordinates.wPtr); %uppdatera displayen
WaitSecs(.5);
sca;


%----------------------------------------------------------------------
%                            organise data
%----------------------------------------------------------------------

% all_eye_data    = cell(1,length(settings.subjects));
main_result     = cell(1,length(settings.subjects));


for isubject = 1:length(settings.subjects)

    isubject

    tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data_tmp = tmp.data_tmp;

    trlinfo = cell2mat(data_tmp.trialinfo);

    idx_trials = [trlinfo.number_trial];

    %%
    %----------------------------------------------------------------------
    %----------------------------------------------------------------------
    %----------------------------- eye data--------------------------------
    %----------------------------------------------------------------------
    %----------------------------------------------------------------------
    % Sample rate is 1000, so 1500 is 1500 samples.
    %----------------------------------------------------------------------

    load(sprintf('/Users/kerrenadmin/Desktop/Postdoc/Project_1/MEG_experiment/output/%02d/eyedata.mat',str2double(settings.subjects{isubject})));


    value_      = fieldnames(eyedata);
    eye_data    = eyedata.(sprintf('%s',value_{5, 1}));


    time_to_incl = settings.time_to_incl;

    idx_dim_start       =~cellfun('isempty',strfind(eye_data.Events.Messages.info, 'TRIALID'));
    idx_start_trial     = find(idx_dim_start);
    time_start_trial    = eye_data.Events.Messages.time(idx_start_trial);
    idx_dim             = strcmp(eye_data.Events.Messages.info, 'STIM_ONSET');
    idx_fix             = strcmp(eye_data.Events.Messages.info, 'FIX_1');
    idx_fix_2           = strcmp(eye_data.Events.Messages.info, 'FIX_2');
    idx_dim_end         =~cellfun('isempty',strfind(eye_data.Events.Messages.info, 'TRIAL_RESULT'));
    %             idx_dim_char    =~cellfun('isempty',strfind(eye_data.Events.Messages.info, 'CHARACTER CHANGE'));

    time_dim_start  = eye_data.Events.Messages.time(idx_dim_start);
    time_dim        = eye_data.Events.Messages.time(idx_dim);
    time_dim_end    = eye_data.Events.Messages.time(logical(idx_dim_end));
    time_fix        = eye_data.Events.Messages.time(idx_fix);
    time_fix_2      = eye_data.Events.Messages.time(idx_fix_2);
    %             time_dim_char   = eye_data.Events.Messages.time(logical(idx_dim_char));

    % Burkhard accidentally put STIM_ONSET twice following each
    % other
    if length(time_dim) >  length(time_dim_start)
        time_dim = time_dim(2:2:end);
    end

    % find trials in neuro data to match trials
    trl_eye_data    = eye_data.Events.Messages.info(idx_dim_start);

    pattern = '\d+';

    numbers_data = [];
    for i = 1:numel(trl_eye_data)
        numbers_data(i,:) = str2double(regexp(trl_eye_data{i}, pattern, 'match'));
    end


    trl_to_keep = ismember(numbers_data,idx_trials);


    time_dim_start  = time_dim_start(trl_to_keep);
    time_dim        = time_dim(trl_to_keep);
    time_fix        = time_fix(trl_to_keep);
    time_fix_2       = time_fix_2(trl_to_keep);

    %             for i = 1:length(time_dim_char)
    %                 which_trial(i) = nearest(time_dim_start,time_dim_char(i));
    %             end

    tstamps_dim_start       = time_dim_start==eye_data.Samples.time;
    tstamps_dim             = time_dim==eye_data.Samples.time;
    tstamps_fix             = time_fix==eye_data.Samples.time;
    tstamps_fix_2             = time_fix_2==eye_data.Samples.time;
    %             tstamps_dim_char        = time_dim_char==eye_data.Samples.time;
    [samples_dim, ~]        = ind2sub(size(tstamps_dim), find(tstamps_dim==1));
    [samples_dim_start, ~]  = ind2sub(size(tstamps_dim_start), find(tstamps_dim_start==1));
    [samples_fix, ~]        = ind2sub(size(tstamps_fix), find(tstamps_fix==1));
    [samples_fix_2, ~]        = ind2sub(size(tstamps_fix_2), find(tstamps_fix_2==1));
    %             [samples_dim_char, ~]   = ind2sub(size(tstamps_dim_char), find(tstamps_dim_char==1));

    for irow = 1:length(samples_dim)


        data_tmp.trialinfo{irow, 1}.samples_onset_trial = samples_dim_start(irow);
        data_tmp.trialinfo{irow, 1}.fix_1               = samples_fix(irow)-samples_dim(irow); % before stim onset samples_dim is stim 1 onset
        data_tmp.trialinfo{irow, 1}.fix_2               = samples_fix_2(irow)-samples_dim(irow); % after stim onset samples_dim is stim 1 onset
        data_tmp.trialinfo{irow, 1}.samples_stim_onset  = samples_dim(irow);
        data_tmp.trialinfo{irow, 1}.event_types         = eye_data.EVENT_TYPES;

        TOI         = time_dim(irow)+time_to_incl(1):time_dim(irow)+time_to_incl(2)-1; % time for trial in original samples from first stim onset
        TOI_samples = samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1; % time for trial

        idx_1                                       = ismember(eye_data.Events.Efix.start,TOI);
        data_tmp.trialinfo{irow, 1}.fixation_start  = eye_data.Events.Efix.start(idx_1)-time_dim_start(irow); % start time of fixation, from start of trial
        data_tmp.trialinfo{irow, 1}.fixation_end    = eye_data.Events.Efix.end(idx_1)-time_dim_start(irow); % end time of fixation, 
        data_tmp.trialinfo{irow, 1}.fixation_posY   = eye_data.Events.Efix.posY(idx_1);
        data_tmp.trialinfo{irow, 1}.fixation_posX   = eye_data.Events.Efix.posX(idx_1);
        data_tmp.trialinfo{irow, 1}.fixation_dur    = eye_data.Events.Efix.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!
        
        if sum(data_tmp.trialinfo{irow, 1}.fixation_end > length(TOI))>0
            idx_to_keep = data_tmp.trialinfo{irow, 1}.fixation_end < length(TOI);

            data_tmp.trialinfo{irow, 1}.fixation_start  = data_tmp.trialinfo{irow, 1}.fixation_start(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.fixation_end    = data_tmp.trialinfo{irow, 1}.fixation_end(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.fixation_posY   = data_tmp.trialinfo{irow, 1}.fixation_posY(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.fixation_posX   = data_tmp.trialinfo{irow, 1}.fixation_posX(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.fixation_dur    = data_tmp.trialinfo{irow, 1}.fixation_dur(idx_to_keep);
        end

        idx_1                                       = ismember(eye_data.Events.Esacc.start,TOI);
        data_tmp.trialinfo{irow, 1}.sacc_start      = eye_data.Events.Esacc.start(idx_1)-time_dim_start(irow);
        data_tmp.trialinfo{irow, 1}.sacc_end        = eye_data.Events.Esacc.end(idx_1)-time_dim_start(irow);
        data_tmp.trialinfo{irow, 1}.sacc_posY       = eye_data.Events.Esacc.posY(idx_1);
        data_tmp.trialinfo{irow, 1}.sacc_posX       = eye_data.Events.Esacc.posX(idx_1);
        data_tmp.trialinfo{irow, 1}.sacc_dur        = eye_data.Events.Esacc.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


        if sum(data_tmp.trialinfo{irow, 1}.sacc_end > length(TOI))>0
            idx_to_keep = data_tmp.trialinfo{irow, 1}.sacc_end < length(TOI);

            data_tmp.trialinfo{irow, 1}.sacc_start  = data_tmp.trialinfo{irow, 1}.sacc_start(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.sacc_end    = data_tmp.trialinfo{irow, 1}.sacc_end(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.sacc_posY  = data_tmp.trialinfo{irow, 1}.sacc_posY(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.sacc_posX    = data_tmp.trialinfo{irow, 1}.sacc_posX(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.sacc_dur  = data_tmp.trialinfo{irow, 1}.sacc_dur(idx_to_keep);
       
        end

        idx_1                                       = ismember(eye_data.Events.Eblink.start,TOI);
        data_tmp.trialinfo{irow, 1}.blink_start     = eye_data.Events.Eblink.start(idx_1)-time_dim_start(irow);
        data_tmp.trialinfo{irow, 1}.blink_end       = eye_data.Events.Eblink.end(idx_1)-time_dim_start(irow);
        data_tmp.trialinfo{irow, 1}.blink_dur       = eye_data.Events.Eblink.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


        if sum(data_tmp.trialinfo{irow, 1}.blink_end > length(TOI))>0
            idx_to_keep = data_tmp.trialinfo{irow, 1}.blink_end < length(TOI);

            data_tmp.trialinfo{irow, 1}.blink_start  = data_tmp.trialinfo{irow, 1}.blink_start(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.blink_end    = data_tmp.trialinfo{irow, 1}.blink_end(idx_to_keep);
            data_tmp.trialinfo{irow, 1}.blink_dur  = data_tmp.trialinfo{irow, 1}.blink_dur(idx_to_keep);

        end


        if length(eye_data.Samples.posX)-samples_dim(irow) > time_to_incl(2)

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow))+time_to_incl(1):eye_data.Samples.time(samples_dim(irow))+time_to_incl(2)-1;
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];
            
            [idx_ds,~]                                              = ismember(round(tmp,3),round(data_tmp.time,3));
           
            data_tmp.trialinfo{irow, 1}.TOI                         = [tmp(idx_ds),tmp(end)];

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow))+time_to_incl(1):eye_data.Samples.time(samples_dim(irow))+time_to_incl(2)-1;
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];


            data_tmp.trialinfo{irow, 1}.sacc_start                  = tmp(data_tmp.trialinfo{irow, 1}.sacc_start);
            data_tmp.trialinfo{irow, 1}.sacc_end                    = tmp(data_tmp.trialinfo{irow, 1}.sacc_end);
            data_tmp.trialinfo{irow, 1}.sacc_dur                    = data_tmp.trialinfo{irow, 1}.sacc_end-data_tmp.trialinfo{irow, 1}.sacc_start; % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


            data_tmp.trialinfo{irow, 1}.blink_start                 = tmp(data_tmp.trialinfo{irow, 1}.blink_start);
            data_tmp.trialinfo{irow, 1}.blink_end                   = tmp(data_tmp.trialinfo{irow, 1}.blink_end);
            data_tmp.trialinfo{irow, 1}.blink_dur                   = data_tmp.trialinfo{irow, 1}.blink_end-data_tmp.trialinfo{irow, 1}.blink_start;

            data_tmp.trialinfo{irow, 1}.fixation_start              = tmp(data_tmp.trialinfo{irow, 1}.fixation_start);
            data_tmp.trialinfo{irow, 1}.fixation_end                = tmp(data_tmp.trialinfo{irow, 1}.fixation_end);
            data_tmp.trialinfo{irow, 1}.fixation_dur                = data_tmp.trialinfo{irow, 1}.fixation_end-data_tmp.trialinfo{irow, 1}.fixation_start;




            tmp                                                     = eye_data.Samples.posX(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1);
            data_tmp.trialinfo{irow, 1}.posX                        = [tmp(idx_ds);tmp(end)];


            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.posY(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1);
            data_tmp.trialinfo{irow, 1}.posY                        = [tmp(idx_ds);tmp(end)];

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.pa(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1,1);
            data_tmp.trialinfo{irow, 1}.pupil                       = [tmp(idx_ds);tmp(end)];

          

            tmp                                                     = [];

        else

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];
            
            [idx_ds,~]                                              = ismember(round(tmp,3),round(data_tmp.time,3));
 
            data_tmp.trialinfo{irow, 1}.TOI                         = tmp(idx_ds);

            tmp                                                     = eye_data.Samples.posX(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            data_tmp.trialinfo{irow, 1}.posX                        = tmp(idx_ds);

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.posY(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            data_tmp.trialinfo{irow, 1}.posY                        = tmp(idx_ds);

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.pa(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX),1);
            data_tmp.trialinfo{irow, 1}.pupil                       = tmp(idx_ds);

           

            tmp                                                     = [];
        end


             data_tmp.trialinfo{irow, 1}.rear_wing      = settings.rear_wing_rectangle;
             data_tmp.trialinfo{irow, 1}.window         = settings.window_rectangle;
             data_tmp.trialinfo{irow, 1}.wheel_back     = settings.wheel_back;
             data_tmp.trialinfo{irow, 1}.wheel_front    = settings.wheel_front;

             data_tmp.trialinfo{irow, 1}.my_rect        = my_rect;
             data_tmp.trialinfo{irow, 1}.coordinates    = coordinates;


    end

    if settings.plot == 1
        %% plot one participants x and y positions

        % centre data to fixation cross

        data_to_plot = [];

        trlinfo = cell2mat(data_tmp.trialinfo);

        reward_structure = [trlinfo.reward_structure];

        reward_structure       = strsplit(reward_structure);
        reward_structure(1)    = [];
        idx                    = [];
        % Loop through each entry in the reward_structure
        for i = 1:numel(reward_structure)
            % Count the total number of characters in each entry
            num_characters = numel(reward_structure{i});
            if num_characters == 2
                idx(i) = 1;
            elseif num_characters == 4
                idx(i) = 2;
            end
        end

     
        for irow = 1:numel(data_tmp.trialinfo)

            data_to_plot.posX(irow,:) = ceil(data_tmp.trialinfo{irow, 1}.posX);
            data_to_plot.posY(irow,:) = round(data_tmp.trialinfo{irow, 1}.posY);
        end

        data_to_plot.posX = data_to_plot.posX(idx==1,:);
        data_to_plot.posY = data_to_plot.posY(idx==1,:);

        data_to_plot.posX(data_to_plot.posX > 1280) = NaN;
        data_to_plot.posY(data_to_plot.posY > 1024) = NaN;

        data_to_plot.posX(data_to_plot.posX < 0) = NaN;
        data_to_plot.posY(data_to_plot.posY < 0) = NaN;

        % change fs
        idx_ds = round(linspace(1,size(data_to_plot.posX,2),size(data_to_plot.posX,2)/(settings.ori_sr/settings.new_sr)));

        data_to_plot.posX = data_to_plot.posX(:,idx_ds);
        data_to_plot.posY = data_to_plot.posY(:,idx_ds);


        matrix_to_plot = data_to_plot;
        hheatmap = zeros(coordinates.wRect(3), coordinates.wRect(4),size(matrix_to_plot.posX,2));
        for irow = 1:size(matrix_to_plot.posX,1)
            irow
            for itime = 1:size(matrix_to_plot.posX,2)
                if (~isnan(round(matrix_to_plot.posX(irow,itime))) && ~isnan(round(matrix_to_plot.posY(irow,itime))))
                    hheatmap(ceil(matrix_to_plot.posX(irow,itime)),round(matrix_to_plot.posY(irow,itime)),itime) = 1;
                end
            end
        end
        hheatmap(hheatmap==0)=NaN;

        hheatmap = squeeze(nanmean(hheatmap,3));


        % Create figure
        figure1 = figure('Renderer', 'painters', 'Position', [0, 0, coordinates.wRect(3), coordinates.wRect(4)]);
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

        II = imshow(centered_matrix,'Parent',ax1);

        set(II,'AlphaData',.5);

        

        % add a frame here: settings.rear_wing_rectangle = [350 340 450 520]; %x1 = 350, y1 = 340, x2 = 450, y2 = 520

        x1 = settings.rear_wing_rectangle(1);
        y1 = settings.rear_wing_rectangle(2);
        x2 = settings.rear_wing_rectangle(3);
        y2 = settings.rear_wing_rectangle(4);

        % Calculate width and height of the rectangle
        rect_width = x2 - x1;
        rect_height = y2 - y1;

        % Add a rectangle (frame) to the figure
        rectangle('Position', [x1, y1, rect_width, rect_height], 'EdgeColor', 'r', 'LineWidth', 2);

        title('one participant gaze position')

    

    %%
    %
        videoFilename = 'eye_movement_trail.mp4';
        video = VideoWriter(videoFilename, 'MPEG-4');
        video.FrameRate = 30; % Frames per second
        open(video);
        % Set up the trail
        trail_length = 50; % Number of points in the tail
        trail = nan(trail_length, 2); % Initialize trail
    
        % Set fixed axes limits
        x_limits = [0 1280];
        y_limits = [0 1024];
    
        for i = 1:length(data_to_plot.posX)
            % Update the trail
            trail = [trail; data_to_plot.posX(i), data_to_plot.posY(i)];
            trail = trail(2:end, :); % Remove the oldest point
    
            % Clear the figure
            clf;
            hold on;
    
            % Plot the trail
            for j = 1:trail_length
                alpha = j / trail_length; % Compute transparency
                if ~isnan(trail(j, 1))
                    scatter(trail(j, 1), trail(j, 2), 36, 'b', 'filled', 'MarkerFaceAlpha', alpha, 'MarkerEdgeAlpha', alpha);
                end
            end
    
            % Plot the current position
            scatter(data_to_plot.posX(i), data_to_plot.posY(i), 50, 'r', 'filled');
    
            % Set axes limits
            xlim(x_limits);
            ylim(y_limits);
    
            % Capture the frame
            frame = getframe(gcf);
            writeVideo(video, frame);
        end

    end

    filename = fullfile('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/preprocessed/', sprintf('epoched_data_%s.mat', settings.subjects{isubject}));

    % Save the data to the file
    save(filename, 'data_tmp', '-v7.3');

    clearvars -except settings isubject coordinates my_rect

end