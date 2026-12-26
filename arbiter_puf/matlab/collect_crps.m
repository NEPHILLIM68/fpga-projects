clc;
clear;

%% PARAMETERS
PORT = "COM8";
BAUD = 115200;

CHALLENGE_BYTES = 8;   % 64-bit
RESPONSE_BYTES  = 8;   % 64-bit
NUM_CH = 100000;

%% FIXED RANDOM CHALLENGES
rng(1);   % fixed seed
challenge_set = uint8(randi([0 255], NUM_CH, CHALLENGE_BYTES));

%% CSV FILE SETUP
csvFile = "XOR_puf_crps.csv";

if isfile(csvFile)
    try
        delete(csvFile);
    catch
        fprintf("File is open. Close it and press ENTER...\n");
        pause;
        delete(csvFile);
    end
end

fid = fopen(csvFile,'w');
fprintf(fid,"Index,Challenge,Response\n");

%% OPEN SERIAL PORT
s = serialport(PORT, BAUD);
configureTerminator(s, 0);
s.Timeout = 3;
flush(s);

fprintf("=== CRP COLLECTION START ===\n\n");

%% COLLECT CRPs
for k = 1:NUM_CH

    % rest every 10k CRPs
    if mod(k,10000) == 0
        fprintf("---- %d CRPs collected | resting 1 min ----\n\n", k);
        pause(60);
    end

    flush(s);
    challenge = challenge_set(k,:);

    % send challenge
    write(s, challenge, "uint8");
    pause(0.02);

    % wait for response
    while s.NumBytesAvailable < RESPONSE_BYTES
        pause(0.001);
    end

    raw = read(s, RESPONSE_BYTES, "uint8");
    raw = fliplr(raw);

    % convert to uint64
    response = uint64(0);
    for i = 1:RESPONSE_BYTES
        response = bitor(bitshift(response,8), uint64(raw(i)));
    end

    % PRINT CRP (as requested)
    fprintf("CRP %06d | Challenge : %s | Response : %016X\n", ...
        k, sprintf('%02X', challenge), response);

    % SAVE CRP
    fprintf(fid,"%06d,%s,%016X\n", ...
        k, sprintf('%02X', challenge), response);
end

%% CLEANUP
fclose(fid);
clear s;

fprintf("\nSaved raw CRPs to %s\n", csvFile);
fprintf("=== CRP COLLECTION END ===\n");
