clc;
clear;

%% PARAMETERS
PORT = "COM8";
BAUD = 115200;

INPUT_CSV  = "basic_arbiter_puf_crps_raw.csv";
REPORT_CSV = "ber_mismatch_report_apuf.csv";

CHALLENGE_BYTES = 8;
RESPONSE_BYTES  = 8;
TOTAL_BITS = RESPONSE_BYTES * 8;

NUM_CHECK = 100;   % <<< SET HERE (100 / 1000 / 10000 / etc.)

%% LOAD STORED CRPs
T = readtable(INPUT_CSV, 'TextType','string');
NUM_TOTAL = height(T);
NUM_USE   = min(NUM_CHECK, NUM_TOTAL);

%% OPEN SERIAL
s = serialport(PORT, BAUD);
configureTerminator(s, 0);
s.Timeout = 3;
flush(s);

%% REPORT FILE SETUP
if isfile(REPORT_CSV)
    try
        delete(REPORT_CSV);
    catch
        fprintf("Report CSV open. Close it and press ENTER...\n");
        pause;
        delete(REPORT_CSV);
    end
end

fid = fopen(REPORT_CSV,'w');
fprintf(fid,"Index,Challenge,OldResponse,NewResponse,BitErrors,BER_percent\n");

fprintf("=== CRP VERIFICATION START (%d CRPs) ===\n\n", NUM_USE);

mismatch_cnt = 0;

%% VERIFY CRPs
for k = 1:NUM_USE

    % rest every 10k checks
    if mod(k,10000) == 0
        fprintf("---- Checked %d CRPs | resting 1 min ----\n", k);
        pause(60);
    end

    % stored data
    challenge_hex = T.Challenge(k);
    old_resp_hex  = T.Response(k);

    challenge = uint8(sscanf(challenge_hex,'%2x').');
    old_resp = uint64(sscanf(old_resp_hex, '%lx'));


    flush(s);

    % send challenge again
    write(s, challenge, "uint8");
    pause(0.02);

    % read new response
    while s.NumBytesAvailable < RESPONSE_BYTES
        pause(0.001);
    end

    raw = read(s, RESPONSE_BYTES, "uint8");
    raw = fliplr(raw);

    new_resp = uint64(0);
    for i = 1:RESPONSE_BYTES
        new_resp = bitor(bitshift(new_resp,8), uint64(raw(i)));
    end

    % BER
    bit_err = sum(bitget(bitxor(old_resp, new_resp), 1:TOTAL_BITS));
    ber = (bit_err / TOTAL_BITS) * 100;

    if bit_err ~= 0
        mismatch_cnt = mismatch_cnt + 1;
    end

    % write report CSV
    fprintf(fid,"%06d,%s,%016X,%016X,%d,%.2f\n", ...
        k, challenge_hex, old_resp, new_resp, bit_err, ber);

    % console print (light)
    if mod(k,1000) == 0
        fprintf("Checked CRP %06d | BER = %.2f %%\n", k, ber);
    end
end

%% SUMMARY
fprintf("\n=== VERIFICATION COMPLETE ===\n");
fprintf("Total CRPs checked      : %d\n", NUM_USE);
fprintf("Mismatched CRPs         : %d\n", mismatch_cnt);
fprintf("Mismatch percentage     : %.2f %%\n", ...
        (mismatch_cnt / NUM_USE) * 100);

fclose(fid);
clear s;

fprintf("Mismatch report saved to %s\n", REPORT_CSV);
