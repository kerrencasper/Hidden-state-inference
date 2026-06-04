clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];

settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};


settings.phases_eye         = {'rev'};
settings.phases_beh         = {'serial reversal learning'};
settings.dim_dimensions     = {'wheels', 'rear wing', 'window'};
settings.time_to_incl       = [-1000 4000];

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



isubject = 34;

isubject

tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
data_tmp = tmp.data_tmp;
trialinfo   = tmp.data_tmp.trialinfo;

trlinfo = cell2mat(data_tmp.trialinfo);


reward_structure = [trlinfo.reward_structure];
reward_structure = strsplit(reward_structure);
reward_structure(1) = [];

for itrial = 1:numel(trialinfo)

    which_first_stimulus        = trialinfo{itrial}.which_first_stimulus;
    which_second_stimulus       = trialinfo{itrial}.which_second_stimulus;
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
idx = [trlinfo.dimensions]>0;

cfg         = [];
cfg.trials  = idx;
data    = ft_selectdata(cfg,data_tmp);

trlinfo = cell2mat(data.trialinfo);

nitems = size(data.trial,1);


%% plot one participants x and y positions

data_to_plot = [];


data_to_plot.fix_on = NaN(numel(data.trialinfo),40);
data_to_plot.fix_off = NaN(numel(data.trialinfo),40);
data_to_plot.fix_dur = NaN(numel(data.trialinfo),40);
data_to_plot.fix_x = NaN(numel(data.trialinfo),40);
data_to_plot.fix_y = NaN(numel(data.trialinfo),40);

trial_lengths   = cellfun(@(x) length(x.posX), data.trialinfo);
max_len         = max(trial_lengths);

n_trials = numel(data.trialinfo);
data_to_plot.posX    = nan(n_trials, max_len);
data_to_plot.posY    = nan(n_trials, max_len);


for irow = 1:n_trials
    posX = data.trialinfo{irow}.posX;
    posY = data.trialinfo{irow}.posY;

    len = length(posX);
    data_to_plot.posX(irow, 1:len) = ceil(posX);
    data_to_plot.posY(irow, 1:len) = round(posY);

    data_to_plot.fix_on(irow, 1:length(data.trialinfo{irow}.fixation_start)) = data.trialinfo{irow}.fixation_start;
    data_to_plot.fix_off(irow, 1:length(data.trialinfo{irow}.fixation_end)) = data.trialinfo{irow}.fixation_end;
    data_to_plot.fix_dur(irow, 1:length(data.trialinfo{irow}.fixation_dur)) = data.trialinfo{irow}.fixation_dur;
    data_to_plot.fix_x(irow, 1:length(data.trialinfo{irow}.fixation_posX)) = ceil(data.trialinfo{irow}.fixation_posX);
    data_to_plot.fix_y(irow, 1:length(data.trialinfo{irow}.fixation_posY)) = ceil(data.trialinfo{irow}.fixation_posY);
end

% interpolate nans using linear interpolation
data_to_plot.posX = interpolate_data(data_to_plot.posX);
data_to_plot.posY = interpolate_data(data_to_plot.posY);


% restrict to -.5 to reaction time (after button press, feedback is
% shown)

RT = [trlinfo.reaction_time];
TOI = data.trialinfo{1}.TOI;




IMG_W_PX = 1280;  IMG_H_PX = 1024;   % image native size
SCR_W = 1280;     SCR_H = 1024;      % screen size
scale_used = 0.8 * (SCR_H / 1024);   % same as show_image
dstRect = [0, 0, IMG_W_PX*scale_used, IMG_H_PX*scale_used];  % where the image was drawn

SIGMA_PX = 36;
kerHalf = ceil(3*SIGMA_PX);
[gx, gy] = meshgrid(-kerHalf:kerHalf, -kerHalf:kerHalf);
G = exp(-(gx.^2 + gy.^2) / (2*SIGMA_PX^2)); G = G / sum(G(:));

nTrials = numel(data.trialinfo);
gaze_density_fix   = zeros(SCR_H, SCR_W, nTrials, 'single');     % fixation (screen space)
gaze_density_scene = zeros(IMG_H_PX, IMG_W_PX, nTrials, 'single');% scene (image space)
exploration_fix    = nan(nTrials,1);
exploration_scene  = nan(nTrials,1);

for t = 1:nTrials
    % --- per- trial time vector (FIX: was data.trialinfo{1}) ---
    TOI = data.trialinfo{t}.TOI(:);           % time aligned to image onset (0 = image onset)

    xs = double(data_to_plot.posX(t,:))';     % screen coords
    ys = double(data_to_plot.posY(t,:))';
    ok = isfinite(xs) & isfinite(ys) & xs>=1 & xs<=SCR_W & ys>=1 & ys<=SCR_H;
    xs = xs(ok); ys = ys(ok);
    tt = TOI(1:numel(ok)); tt = tt(ok);       % trim TOI to samples kept

    % -------- FIXATION PERIOD: TOI < 0 (SCREEN SPACE, NO SCALING) --------
    mFix = tt < 0;                                  % FIXED
    if any(mFix)
        x_fix = round(xs(mFix)); y_fix = round(ys(mFix));
        dens_fix = accumarray([y_fix x_fix], 1, [SCR_H SCR_W], @sum, 0);
        s = sum(dens_fix(:)); if s>0, dens_fix = dens_fix/s; end
        dens_fix_sm = conv2(dens_fix, G, 'same');
        gaze_density_fix(:,:,t) = dens_fix_sm;
    end

    % -------- SCENE PERIOD: TOI >= 0 (MAP TO IMAGE SPACE) --------
    W_s = round(IMG_W_PX * scale_used);
    H_s = round(IMG_H_PX * scale_used);
    x0  = floor((SCR_W - W_s)/2) + 1;              % centered placement
    y0  = floor((SCR_H - H_s)/2) + 1;

    mScn = tt >= 0 & tt <= 4;                       % FIXED
    if any(mScn)
        xs_s = xs(mScn); ys_s = ys(mScn);
        on_img = xs_s >= x0 & xs_s <= (x0+W_s-1) & ys_s >= y0 & ys_s <= (y0+H_s-1);
        xs_s = xs_s(on_img); ys_s = ys_s(on_img);

        % screen → image pixels
        x_img = (xs_s - (x0-1)) / scale_used;
        y_img = (ys_s - (y0-1)) / scale_used;

        x_pix = max(min(round(x_img), IMG_W_PX), 1);
        y_pix = max(min(round(y_img), IMG_H_PX), 1);

        dens_scn = accumarray([y_pix x_pix], 1, [IMG_H_PX IMG_W_PX], @sum, 0);
        s = sum(dens_scn(:)); if s>0, dens_scn = dens_scn/s; end
        dens_scn_sm = conv2(dens_scn, G, 'same');
        gaze_density_scene(:,:,t) = dens_scn_sm;
    end
end


% fixation


% ---- Build an across-trial map (sum, not mean) ----
map = nansum(gaze_density_fix, 3);      % sum keeps salient peaks
% If you truly want the average, use nanmean, but peaks will be smaller.

% ---- Robust contrast stretch (percentile scaling) ----
vals = map(isfinite(map) & map>0);
if isempty(vals), vals = 0; end
lo = prctile(vals, 70);                 % raise if too faint; lower if too saturated
hi = prctile(vals, 99.7);               % tighten this to boost contrast
map_disp = (map - lo) ./ max(hi - lo, eps);
map_disp = min(max(map_disp, 0), 1);    % clip to [0,1]

% Optional extra pop:
gamma = 0.8;                            % <1 spreads midtones; >1 sharpens hotspots
map_disp = map_disp.^gamma;

% ---- Overlay with constant (or floored) alpha ----
alpha_const   = 0.65;                   % fixed opacity; increase to make it bolder
alpha_floor   = 0.25;                   % minimum opacity everywhere
alpha_vary    = 0.55;                   % additional opacity scaled by map
alphaMap = alpha_floor + alpha_vary * map_disp;   % range ~[0.25,0.8]

% ---- Background image (your code) ----
image_file_1 = '1_5_5.png';
[imgRGB, ~]  = imread(image_file_1);
imgGray      = rgb2gray(imgRGB);
imgGray      = imresize(imgGray, [IMG_H_PX IMG_W_PX]);  % 1024×1280

% ---- Plot ----
figure('Color','w');
imshow(imgGray, []); hold on;
h = imshow(map_disp);                    % values already 0..1
set(h, 'AlphaData', alphaMap);
axis image off; colormap(gca, 'hot'); colorbar;
caxis([0 1]);                            % match our 0..1 scaling
title('Fixation-period gaze density (screen space)');




% on screen car

scene_map = nansum(gaze_density_scene,3);       % image space (1024×1280)
vals = scene_map(scene_map>0); if isempty(vals), vals = 0; end
lo = prctile(vals,70); hi = prctile(vals,99.7);
scene_disp = min(max((scene_map-lo)/max(hi-lo,eps),0),1).^0.9;

% scale both image and heatmap to on-screen size
[imgRGB,~] = imread('1_5_5.png');
imgScaled  = imresize(rgb2gray(imgRGB), [H_s, W_s]);
scene_scaled = imresize(scene_disp, [H_s, W_s], 'bilinear');
alphaMap = 0.25 + 0.65*scene_scaled;

% --- your code above computes: scene_scaled (H_s×W_s in [0,1]) and alphaMap (H_s×W_s) ---
[imgRGB,~] = imread('1_5_5.png');
imgScaled   = imresize(rgb2gray(imgRGB), [H_s, W_s]);        % grayscale background
bg_rgb      = im2double(repmat(imgScaled, [1 1 3]));         % H_s×W_s×3, in [0,1]

% Heatmap colors in RGB (using your axes colormap 'hot')
lut     = hot(256);
hm_rgb  = ind2rgb(gray2ind(scene_scaled, 256), lut);         % H_s×W_s×3
alpha3  = repmat(alphaMap, [1 1 3]);                         % expand alpha to 3 channels

% ---------- Choose blend mode ----------
BLEND = 'add';   % 'add' or 'screen'

switch BLEND
    case 'add'
        gain = 0.9;                                         % strength of overlay
        comp = bg_rgb + gain .* (alpha3 .* hm_rgb);         % ADDITIVE blend
        comp = min(comp, 1);                                 % clip to [0,1]
    case 'screen'
        % Screen preserves highlights and never darkens
        comp = 1 - (1 - bg_rgb) .* (1 - alpha3 .* hm_rgb);  % SCREEN blend
    otherwise
        error('BLEND must be ''add'' or ''screen''.');
end

% Put the composited patch onto a full-screen canvas in the same centered rect
canvas = zeros(SCR_H, SCR_W, 3);
canvas(y0:y0+H_s-1, x0:x0+W_s-1, :) = comp;

% ---- Display (no colormap on the axes so the car stays gray) ----
figure('Color','w');
imshow(canvas); axis image ij off;
title('Scene-period density over centered, scaled image (additive blend, white bg)');
colorbar('off');


% ---- Display (no colormap on the axes so the car stays gray) ----
figure('Color','w');
imshow(canvas); axis image ij off;
title('Scene-period density over centered, scaled image (additive blend)');
colorbar('off');    % heat is baked into RGB; no scalar colorbar needed



%% Example plot
% imagesc(gaze_density_smoothed(:,:,1)); axis image; set(gca,'YDir','normal');
% title(sprintf('%s bins: %dx%d | Expl=%.4f', upper(MODE), NX, NY, exploration_index(1)));
% xlabel('X bins'); ylabel('Y bins'); colorbar;


% centre data to fixation cross

data_to_plot = [];


data_to_plot.fix_on = NaN(numel(data.trialinfo),40);
data_to_plot.fix_off = NaN(numel(data.trialinfo),40);
data_to_plot.fix_dur = NaN(numel(data.trialinfo),40);
data_to_plot.fix_x = NaN(numel(data.trialinfo),40);
data_to_plot.fix_y = NaN(numel(data.trialinfo),40);

trial_lengths   = cellfun(@(x) length(x.posX), data.trialinfo);
max_len         = max(trial_lengths);

n_trials = numel(data.trialinfo);
data_to_plot.posX    = nan(n_trials, max_len);
data_to_plot.posY    = nan(n_trials, max_len);


for irow = 1:n_trials
    posX = data.trialinfo{irow}.posX;
    posY = data.trialinfo{irow}.posY;

    len = length(posX);
    data_to_plot.posX(irow, 1:len) = ceil(posX);
    data_to_plot.posY(irow, 1:len) = round(posY);

    data_to_plot.fix_on(irow, 1:length(data.trialinfo{irow}.fixation_start)) = data.trialinfo{irow}.fixation_start;
    data_to_plot.fix_off(irow, 1:length(data.trialinfo{irow}.fixation_end)) = data.trialinfo{irow}.fixation_end;
    data_to_plot.fix_dur(irow, 1:length(data.trialinfo{irow}.fixation_dur)) = data.trialinfo{irow}.fixation_dur;
    data_to_plot.fix_x(irow, 1:length(data.trialinfo{irow}.fixation_posX)) = ceil(data.trialinfo{irow}.fixation_posX);
    data_to_plot.fix_y(irow, 1:length(data.trialinfo{irow}.fixation_posY)) = ceil(data.trialinfo{irow}.fixation_posY);
end

%         fprintf('All %d trials padded to max length = %d samples.\n', n_trials, max_len);

% interpolate nans using linear interpolation
data_to_plot.posX = interpolate_data(data_to_plot.posX);
data_to_plot.posY = interpolate_data(data_to_plot.posY);


% restrict to -.5 to reaction time (after button press, feedback is
% shown)

RT = [trlinfo.reaction_time];
TOI = data.trialinfo{1}.TOI;


idx_time = NaN(size(RT,2),size(TOI,2));
for irow = 1:size(RT,2)
    idx_time(irow,:)                = TOI < RT(irow)+2.5 & TOI>=2.5; % add 2.5 because it is after second cue onset
end

data_to_plot.posX(~idx_time) = NaN;
data_to_plot.posY(~idx_time) = NaN;


% restrict to time window for fixation

idx_time = data_to_plot.fix_on > 0;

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



    x_1 = settings.rear_wing_polygon.x;
    y_1 = settings.rear_wing_polygon.y;




    x_1_1 = settings.window_rectangle.x;
    y_1_1 = settings.window_rectangle.y;




% Calculate width and height of the rectangle


matrix_to_plot = data_to_plot;
hheatmap = zeros(data.trialinfo{1}.coordinates.wRect(3), data.trialinfo{1}.coordinates.wRect(4),size(matrix_to_plot.posX,2));
for irow = 1:size(matrix_to_plot.posX,1)

    for itime = 1:size(matrix_to_plot.posX,2)
        if (~isnan(round(matrix_to_plot.posX(irow,itime))) && ~isnan(round(matrix_to_plot.posY(irow,itime))))
            hheatmap(ceil(matrix_to_plot.posX(irow,itime)),round(matrix_to_plot.posY(irow,itime)),itime) = hheatmap(ceil(matrix_to_plot.posX(irow,itime)),round(matrix_to_plot.posY(irow,itime)),itime)+1;
        end
    end
end
hheatmap(hheatmap==0)=NaN;
hheatmap(hheatmap>0)=NaN;

hheatmap = squeeze(nanmean(hheatmap,3));

% hheatmap = imgaussfilt(hheatmap,1);



% Create figure
figure1 = figure('Renderer', 'painters', 'Position', [0, 0, data.trialinfo{1}.coordinates.wRect(3)-1, data.trialinfo{1}.coordinates.wRect(4)-1]);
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


hold on
plot(ax2, x_1, y_1, 'r-', 'LineWidth', 2);


shift_y = 10; % shift down by 10 pixels

% Rear wheel
x1_back = settings.wheel_back(1) + 25;
x2_back = settings.wheel_back(3) + 25;
y1_back = settings.wheel_back(2);
y2_back = settings.wheel_back(4);
cx_back = (x1_back + x2_back) / 2;
cy_back = (y1_back + y2_back) / 2 + shift_y;
r_back = 1.3*min((x2_back - x1_back), (y2_back - y1_back)) / 2;
hold on
viscircles(ax2, [cx_back cy_back], r_back, 'Color', 'r', 'LineWidth', 2);

% Front wheel
x1_front = settings.wheel_front(1) - 25;
x2_front = settings.wheel_front(3) - 25;
y1_front = settings.wheel_front(2);
y2_front = settings.wheel_front(4);
cx_front = (x1_front + x2_front) / 2;
cy_front = (y1_front + y2_front) / 2 + shift_y;
r_front = 1.3*min((x2_front - x1_front), (y2_front - y1_front)) / 2;
hold on
viscircles(ax2, [cx_front cy_front], r_front, 'Color', 'r', 'LineWidth', 2);



hold on
plot(ax2, x_1_1, y_1_1, 'r-', 'LineWidth', 2);



title('one participant gaze position')


