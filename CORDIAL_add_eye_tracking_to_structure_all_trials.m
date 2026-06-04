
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

sca;

%----------------------------------------------------------------------
%                            organise data
%----------------------------------------------------------------------


eye_info = cell(351,1);

for isubject = 1:length(settings.subjects)

    isubject

    tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data_tmp = tmp.data_tmp;

    trlinfo = cell2mat(data_tmp.trialinfo);

   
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

   
    tstamps_dim_start       = time_dim_start==eye_data.Samples.time;
    tstamps_dim             = time_dim==eye_data.Samples.time;
    tstamps_fix             = time_fix==eye_data.Samples.time;
    tstamps_fix_2             = time_fix_2==eye_data.Samples.time;
  
    [samples_dim, ~]        = ind2sub(size(tstamps_dim), find(tstamps_dim==1));
    [samples_dim_start, ~]  = ind2sub(size(tstamps_dim_start), find(tstamps_dim_start==1));
    [samples_fix, ~]        = ind2sub(size(tstamps_fix), find(tstamps_fix==1));
    [samples_fix_2, ~]        = ind2sub(size(tstamps_fix_2), find(tstamps_fix_2==1));
  
    for irow = 1:length(samples_dim)


        eye_info{irow, 1}.samples_onset_trial = samples_dim_start(irow);
        eye_info{irow, 1}.fix_1               = samples_fix(irow)-samples_dim(irow); % before stim onset samples_dim is stim 1 onset
        eye_info{irow, 1}.fix_2               = samples_fix_2(irow)-samples_dim(irow); % after stim onset samples_dim is stim 1 onset
        eye_info{irow, 1}.samples_stim_onset  = samples_dim(irow);
        eye_info{irow, 1}.event_types         = eye_data.EVENT_TYPES;

        TOI         = time_dim(irow)+time_to_incl(1):time_dim(irow)+time_to_incl(2)-1; % time for trial in original samples from first stim onset
        TOI_samples = samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1; % time for trial

        idx_1                                       = ismember(eye_data.Events.Efix.start,TOI);
        eye_info{irow, 1}.fixation_start  = eye_data.Events.Efix.start(idx_1)-time_dim_start(irow); % start time of fixation, from start of trial
        eye_info{irow, 1}.fixation_end    = eye_data.Events.Efix.end(idx_1)-time_dim_start(irow); % end time of fixation, 
        eye_info{irow, 1}.fixation_posY   = eye_data.Events.Efix.posY(idx_1);
        eye_info{irow, 1}.fixation_posX   = eye_data.Events.Efix.posX(idx_1);
        eye_info{irow, 1}.fixation_dur    = eye_data.Events.Efix.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!
        
        if sum(eye_info{irow, 1}.fixation_end > length(TOI))>0
            idx_to_keep = eye_info{irow, 1}.fixation_end < length(TOI);

            eye_info{irow, 1}.fixation_start  = eye_info{irow, 1}.fixation_start(idx_to_keep);
            eye_info{irow, 1}.fixation_end    = eye_info{irow, 1}.fixation_end(idx_to_keep);
            eye_info{irow, 1}.fixation_posY   = eye_info{irow, 1}.fixation_posY(idx_to_keep);
            eye_info{irow, 1}.fixation_posX   = eye_info{irow, 1}.fixation_posX(idx_to_keep);
            eye_info{irow, 1}.fixation_dur    = eye_info{irow, 1}.fixation_dur(idx_to_keep);
        end

        idx_1                                       = ismember(eye_data.Events.Esacc.start,TOI);
        eye_info{irow, 1}.sacc_start      = eye_data.Events.Esacc.start(idx_1)-time_dim_start(irow);
        eye_info{irow, 1}.sacc_end        = eye_data.Events.Esacc.end(idx_1)-time_dim_start(irow);
        eye_info{irow, 1}.sacc_posY       = eye_data.Events.Esacc.posY(idx_1);
        eye_info{irow, 1}.sacc_posX       = eye_data.Events.Esacc.posX(idx_1);
        eye_info{irow, 1}.sacc_dur        = eye_data.Events.Esacc.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


        if sum(eye_info{irow, 1}.sacc_end > length(TOI))>0
            idx_to_keep = eye_info{irow, 1}.sacc_end < length(TOI);

            eye_info{irow, 1}.sacc_start  = eye_info{irow, 1}.sacc_start(idx_to_keep);
            eye_info{irow, 1}.sacc_end    = eye_info{irow, 1}.sacc_end(idx_to_keep);
            eye_info{irow, 1}.sacc_posY  = eye_info{irow, 1}.sacc_posY(idx_to_keep);
            eye_info{irow, 1}.sacc_posX    = eye_info{irow, 1}.sacc_posX(idx_to_keep);
            eye_info{irow, 1}.sacc_dur  = eye_info{irow, 1}.sacc_dur(idx_to_keep);
       
        end

        idx_1                                       = ismember(eye_data.Events.Eblink.start,TOI);
        eye_info{irow, 1}.blink_start     = eye_data.Events.Eblink.start(idx_1)-time_dim_start(irow);
        eye_info{irow, 1}.blink_end       = eye_data.Events.Eblink.end(idx_1)-time_dim_start(irow);
        eye_info{irow, 1}.blink_dur       = eye_data.Events.Eblink.duration(idx_1); % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


        if sum(eye_info{irow, 1}.blink_end > length(TOI))>0
            idx_to_keep = eye_info{irow, 1}.blink_end < length(TOI);

            eye_info{irow, 1}.blink_start  = eye_info{irow, 1}.blink_start(idx_to_keep);
            eye_info{irow, 1}.blink_end    = eye_info{irow, 1}.blink_end(idx_to_keep);
            eye_info{irow, 1}.blink_dur  = eye_info{irow, 1}.blink_dur(idx_to_keep);

        end


        if length(eye_data.Samples.posX)-samples_dim(irow) > time_to_incl(2)

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow))+time_to_incl(1):eye_data.Samples.time(samples_dim(irow))+time_to_incl(2)-1;
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];
            
            [idx_ds,~]                                              = ismember(round(tmp,3),round(data_tmp.time,3));
           
            eye_info{irow, 1}.TOI                         = [tmp(idx_ds),tmp(end)];

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow))+time_to_incl(1):eye_data.Samples.time(samples_dim(irow))+time_to_incl(2)-1;
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];


            eye_info{irow, 1}.sacc_start                  = tmp(eye_info{irow, 1}.sacc_start);
            eye_info{irow, 1}.sacc_end                    = tmp(eye_info{irow, 1}.sacc_end);
            eye_info{irow, 1}.sacc_dur                    = eye_info{irow, 1}.sacc_end-eye_info{irow, 1}.sacc_start; % duration is in 1000Hz sampling, but neurodata is in 250 - REMEMBER THIS!!!


            eye_info{irow, 1}.blink_start                 = tmp(eye_info{irow, 1}.blink_start);
            eye_info{irow, 1}.blink_end                   = tmp(eye_info{irow, 1}.blink_end);
            eye_info{irow, 1}.blink_dur                   = eye_info{irow, 1}.blink_end-eye_info{irow, 1}.blink_start;

            eye_info{irow, 1}.fixation_start              = tmp(eye_info{irow, 1}.fixation_start);
            eye_info{irow, 1}.fixation_end                = tmp(eye_info{irow, 1}.fixation_end);
            eye_info{irow, 1}.fixation_dur                = eye_info{irow, 1}.fixation_end-eye_info{irow, 1}.fixation_start;




            tmp                                                     = eye_data.Samples.posX(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1);
            eye_info{irow, 1}.posX                        = [tmp(idx_ds);tmp(end)];


            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.posY(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1);
            eye_info{irow, 1}.posY                        = [tmp(idx_ds);tmp(end)];

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.pa(samples_dim(irow)+time_to_incl(1):samples_dim(irow)+time_to_incl(2)-1,1);
            eye_info{irow, 1}.pupil                       = [tmp(idx_ds);tmp(end)];

          

            tmp                                                     = [];

        else

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.time(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            tmp                                                     = [(tmp-tmp(1)-1000)/settings.ori_sr];
            
            [idx_ds,~]                                              = ismember(round(tmp,3),round(data_tmp.time,3));
 
            eye_info{irow, 1}.TOI                         = tmp(idx_ds);

            tmp                                                     = eye_data.Samples.posX(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            eye_info{irow, 1}.posX                        = tmp(idx_ds);

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.posY(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX));
            eye_info{irow, 1}.posY                        = tmp(idx_ds);

            tmp                                                     = [];
            tmp                                                     = eye_data.Samples.pa(samples_dim(irow)+time_to_incl(1):length(eye_data.Samples.posX),1);
            eye_info{irow, 1}.pupil                       = tmp(idx_ds);

           

            tmp                                                     = [];
        end


          
             eye_info{irow, 1}.my_rect        = my_rect;
             eye_info{irow, 1}.coordinates    = coordinates;


    end

    

    filename = fullfile('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/preprocessed/', sprintf('eye_data_%s.mat', settings.subjects{isubject}));

    % Save the data to the file
    save(filename, 'eye_info', '-v7.3');

    clearvars -except settings isubject coordinates my_rect

end