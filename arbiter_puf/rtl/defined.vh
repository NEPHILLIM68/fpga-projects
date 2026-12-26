/*`ifndef defined
`define defined

parameter C_LENGTH = 64; // Length of the multiplexer challenge inputs

`endif // defined
*/
`ifndef DEFINED_VH
`define DEFINED_VH

// ===== Constants =====
`define C_LENGTH 64
`define R_LENGTH 64
`define STAGES   128

// Number of parallel APUFs for XOR-PUF
`define N_XOR 1     // Change this to 2,4,8,16 as needed

`endif
