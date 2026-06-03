
clear

% add the rnb_tools library (download from: https://github.com/TomasLenc/rnb_tools)
addpath(genpath('/Users/tomaslenc/projects_git/rnb_tools/src')); 

%% generate  

% number of gridpoints in the pattern
N = 12; 
% number of gridpoints with a sound event
k = 6; 

% generate all possible rhythmic patterns 
patterns_all = generate_rhythms(N, k, ...
    'max_group', 3,... % maximum number of successive sound events
    'max_silence', 3,... % maximum number of successive silent grid points
    'remove_rotations', false); % remove patterns that are cyclical shifts of one another 

%% get syncopation scores

res = []; 

for i_pat=1:size(patterns_all, 1)

    res(i_pat).pat = patterns_all(i_pat,:); 

    % Povel-Essens Cscore assuming beat period of 4 grid points  
    [C_min, best_phase, accents, C_all] = syncopation_pe(res(i_pat).pat, 4); 
    res(i_pat).C_4 = C_min; 
    res(i_pat).best_phase_4 = best_phase; 
    
    % Povel-Essens Cscore assuming beat period of 3 grid points  
    [C_min, best_phase, accents, C_all] = syncopation_pe(res(i_pat).pat, 3); 
    res(i_pat).C_3 = C_min; 
    res(i_pat).best_phase_3 = best_phase; 
        
end

%% subset patterns based on syncopation scores

% crate a mask for patterns that match the criteria
mask = [res.best_phase_4] == 0 & ...    % the best-matching 4-beat starts on the first event
       [res.C_4] <= 3 & ...             % small syncopation score for 4-beat
       [res.C_4] > 0 & ...              % but not 0 (remove almost isochronous patterns)
       [res.C_3] > [res.C_4];           % large syncopation score for 3-beat (prevent triple meter)

% convert to table
tbl = struct2table(res(mask)); 

% print the final patterns to console
patterns = cat(1, res(mask).pat)

%% save metadata 

% save info for each rhythm in a csv file 
tbl.rhythm = [1:size(tbl,1)]'; 
tbl = tbl(:, { 'rhythm', 'pat', 'C_4', 'C_3', 'best_phase_4',  'best_phase_3'}); 
pattern_str = {}; 
for i=1:size(tbl,1)
    pattern_str{i} = num2str( tbl{i,'pat'}); 
end
tbl.pat = pattern_str'; 

writetable(tbl, 'tbl.csv')


%% synthesize audio 

% total duration of the pattern
pattern_dur = 2.5; 

% duration of one gridpoint (determined by pattern duration and number of
% gridpoints)
grid_ioi = pattern_dur / N; 

% load sound event audio waveform 
[s_event, fs] = audioread('ta_synthesised.wav'); 

% prepare empty output directory
if isdir('out')
    rmdir('out', 's')
end
mkdir('out'); 

% synthesize each pattern and save as wav
for i_pat=1:size(patterns, 1)
    
    [s, t] = get_s(patterns(i_pat,:), grid_ioi, fs, 'ir', s_event); 

    fname = fullfile('out', sprintf('rhythm-%02d.wav', i_pat)); 
    audiowrite(fname, s, fs); 

end
























