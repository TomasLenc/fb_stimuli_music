
clear

addpath(genpath('/Users/tomaslenc/projects_git/rnb_tools')); 
addpath(genpath('/Users/tomaslenc/projects_git/ftrsa')); 


%% grahn 

% iois = {
%     '31413'
%     '41331'
%     '43113'
%     '22413'
%     '31422'
%     '43122'
% };

iois = {
    '112314'
    '211134'
    '211413'
    '411231'
    '112422'
    '211224'
    '222114'
    '422112'
    '221331'
    '223113'
    '311322'
    '312213'
};



rhythms_ioi = []; 
rhythms_pat = []; 

for i_rhythm=1:size(iois,1)

    l = iois{i_rhythm}; 

    l(isspace(l)) = []; 
    pat = zeros(1,length(l)); 
    c = 0; 
    pat(c+1) = 1; 
    for i=1:length(l)
        c = c + str2num(l(i)); 
        pat(c+1) = 1; 
    end
    % remove last sound event
    pat(end) = []; 

    rhythms_ioi{i_rhythm, 1} = diff(find(pat)); 
    rhythms_pat{i_rhythm, 1} = pat; 

end

cat(1, rhythms_pat{:})


% get C-score 
for i=1:length(rhythms_pat)
    [C_min, best_phase, accents, C_all] = syncopation_pe(rhythms_pat{i}, 4); 
    fprintf('rhythm-%d C = %d (phase = %d)\n', i, C_min, best_phase);     
end
    



%%
%%
%% generate yourself 


N = 12; 
k = 6; 

patterns_all = generate_rhythms(N, k, 'max_group', 3, 'max_silence', 3, 'remove_rotations', false); 

%%

res = []; 

for i_pat=1:size(patterns_all, 1)

    res(i_pat).pat = patterns_all(i_pat,:); 

    [C_min, best_phase, accents, C_all] = syncopation_pe(res(i_pat).pat, 4); 
    res(i_pat).C_4 = C_min; 
    res(i_pat).best_phase_4 = best_phase; 
    
    [C_min, best_phase, accents, C_all] = syncopation_pe(res(i_pat).pat, 3); 
    res(i_pat).C_3 = C_min; 
    res(i_pat).best_phase_3 = best_phase; 
        
end

%%

mask = [res.best_phase_4] == 0 & [res.C_4] <= 3 & [res.C_4] > 0 & [res.C_3] > [res.C_4]; 

tbl = struct2table(res(mask)); 

patterns = cat(1, res(mask).pat)



%%

pattern_dur = 2.5; 

grid_ioi = pattern_dur / N; 

[s_event, fs] = audioread('ta_synthesised.wav'); 

if isdir('out')
    rmdir('out', 's')
end
mkdir('out'); 

for i_pat=1:size(patterns, 1)
    
    [s, t] = get_s(patterns(i_pat,:), grid_ioi, fs, 'ir', s_event); 

    fname = sprintf('out/rhythm-%02d.wav', i_pat); 
    audiowrite(fname, s, fs); 

end


tbl.rhythm = [1:size(tbl,1)]'; 
tbl = tbl(:, { 'rhythm', 'pat', 'C_4', 'C_3', 'best_phase_4',  'best_phase_3'}); 
pattern_str = {}; 
for i=1:size(tbl,1)
    pattern_str{i} = num2str( tbl{i,'pat'}); 
end
tbl.pat = pattern_str'; 

writetable(tbl, 'tbl.csv')


























