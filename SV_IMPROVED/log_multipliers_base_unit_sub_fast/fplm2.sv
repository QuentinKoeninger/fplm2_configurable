// Computes the logarithm approximation for a 4-bit floating point value

module fplm2(
    input logic [4:0] ma, mb,    // Input mantissa (yes leading 1)
    input logic [2:0] Ea, Eb,
    input logic [2:0] Ecin, 
    input logic Lcin,
    input logic is_ms_mult,
    input logic ma_1, mb_1,

    output logic [3:0] mp,      // Output mantissa (no leading 1)
    output logic [2:0] Ep_nb,
    output logic Ecout, 
    output logic Lcout
);
    logic [3:0] La, Lb, lp;

    log_fplm2_4bit log_approx_a(.M(ma), .l(La), .ms_m_bit(ma_1));
    log_fplm2_4bit log_approx_b(.M(mb), .l(Lb), .ms_m_bit(mb_1));

    assign {Lcout, lp} = {1'b0, La} + {1'b0, Lb} + {4'b0, Lcin};

    assign {Ecout, Ep_nb} = {1'b0, Ea} + {1'b0, Eb} + {1'b0, Ecin};

    anti_log_fplm2_4bit anti_log_approx(.s({Lcout, lp}), .p(mp), .is_ms_mult(is_ms_mult));
endmodule

// I think this works now ... 11/19
// It didn't ... then it did! 11/20
// Module supports 1 24' cfloat, 1 16' bfloat, 1 16' float, or 3 8' cfloat operation(s) per input
// Input/Output Configuration
// - mode = 11:     {1 sign bit, 9 exponent bits, 12 mantissa bits, 2 extra/don't care bits}
//      - Supports one operation per input set, custom 24 bit operation
// - mode = 10:     {1 sign bit, 8 exponent bits, 7 mantissa bits, 8 extra/don't care bits}
//      - Supports one operation per input set, 16 bit Brain Float operation
// - mode = 01:     {1 sign bit, 5 exponent bits, 10 mantissa bits, 8 extra/don't care bits}
//      - Supports one operation per input set, 16 bit half precision operation
// - mode = 00:     {1 sign bit, 3 exponent bits, 4 mantissa bits, 1 sign bit, 3 exponent bits, 4 mantissa bits, 1 sign bit, 3 exponent bits, 4 mantissa bits}
//      - Supports three operations per input set, custom 8 bit operation
module fplm2_conf_16(
    input [23:0] a, b,  // Two input number(s)s
    input [1:0] mode,   // Determines the mode of operation (8' float 00, 16' float 01, 16b' float 10, 24' float, 11)
    output [23:0] p     // One output number(s)
);

    // Un-packed inputs
    logic [4:0] ma [2:0]; 
    logic [4:0] mb [2:0];    // Input mantissa (no leading 1)
    logic       Lcin [2:0];
    logic [2:0] Ea [2:0]; 
    logic [2:0] Eb [2:0];
    logic [2:0] Ecin [2:0];
    logic       is_ms_mult [2:0];
    logic       ma_1 [2:0];
    logic       mb_1 [2:0];

    // Un-packed outputs
    logic [3:0] mp [2:0];
    logic       Lcout [2:0];
    logic [2:0] Ep_nb [2:0];
    logic [2:0] Ep8 [2:0];
    logic [7:0] Ep16b;
    logic [4:0] Ep16;
    logic [8:0] Ep22;
    logic       Ecout [2:0];
    logic       Ep8_cout [2:0];
    logic       Ep16b_cout;
    logic       Ep16_cout;
    logic       Ep22_cout;
    

    // Mantissa Inputs
    assign ma[2] = mode[1] ? (mode[0] ? {1'b1, a[13:10]} : {1'b1, a[14:11]}) : 
                    (mode[0] ? {1'b1, a[17:14]} : {1'b1, a[19:16]});
    assign ma[1] = mode[1] ? (mode[0] ? a[10:6] : {a[11:8], 1'b0}) : 
                    (mode[0] ? a[14:10] : {1'b1, a[11:8]});
    assign ma[0] = mode[1] ? (mode[0] ? a[6:2] : 5'b0) : 
                    (mode[0] ? {a[10:8], 2'b0} : {1'b1, a[3:0]});

    assign mb[2] = mode[1] ? (mode[0] ? {1'b1, b[13:10]} : {1'b1, b[14:11]}) : 
                    (mode[0] ? {1'b1, b[17:14]} : {1'b1, b[19:16]});
    assign mb[1] = mode[1] ? (mode[0] ? b[10:6] : {b[11:8], 1'b0}) : 
                    (mode[0] ? b[14:10] : {1'b1, b[11:8]});
    assign mb[0] = mode[1] ? (mode[0] ? b[6:2] : 5'b0) : 
                    (mode[0] ? {b[10:8], 2'b0} : {1'b1, b[3:0]});

    // Mantissa Carry Inputs
    assign Lcin[2] = (|mode) ? Lcout[1] : 1'b0;
    assign Lcin[1] = mode[0] ? Lcout[0] : 1'b0;
    assign Lcin[0] = 1'b0;

    // Exponent Inputs
    assign Ea[2] = a[22:20];
    assign Ea[1] = mode[1] ? a[19:17] : (mode[0] ? {a[19:18], 1'b0}: a[14:12]);
    assign Ea[0] = mode[1] ? (mode[0] ? a[16:14] : {a[16:15], 1'b0}) : (mode[0] ? 3'b0 : a[6:4]);

    assign Eb[2] = b[22:20];
    assign Eb[1] = mode[1] ? b[19:17] : (mode[0] ? {b[19:18], 1'b0}: b[14:12]);
    assign Eb[0] = mode[1] ? (mode[0] ? b[16:14] : {b[16:15], 1'b0}) : (mode[0] ? 3'b0 : b[6:4]);

    // Exponent Carry Inputs    
    assign Ecin[2] = mode[1] ? {2'b0, Ecout[1]} : (mode[0] ? {2'b0, Ecout[1]} : {2'b0, Lcout[2]});
    assign Ecin[1] = mode[1] ? {2'b0, Ecout[0]} : (mode[0] ? {1'b0, Lcout[2], 1'b0} : {2'b0, Lcout[1]});
    assign Ecin[0] = mode[1] ? (mode[0] ? {2'b0, Lcout[2]} : {1'b0, Lcout[2], 1'b0}) : (mode[0] ? 3'b0 : {2'b0, Lcout[0]});

    // FPLM Configurable Inputs
    assign is_ms_mult[2] = 1'b1;
    assign is_ms_mult[1] = (|mode) ? 1'b0 : 1'b1;
    assign is_ms_mult[0] = (|mode) ? 1'b0 : 1'b1;

    assign ma_1[2] = mode[1] ? (mode[0] ? a[13] : a[14]) : 
                    (mode[0] ? a[17] : a[19]);
    assign ma_1[1] = mode[1] ? (mode[0] ? a[13] : a[14]) : 
                    (mode[0] ? a[17] : a[11]);
    assign ma_1[0] = mode[1] ? (mode[0] ? a[13] : a[14]) : 
                    (mode[0] ? a[17] : a[3]);

    assign mb_1[2] = mode[1] ? (mode[0] ? b[13] : b[14]) : 
                    (mode[0] ? b[17] : b[19]);
    assign mb_1[1] = mode[1] ? (mode[0] ? b[13] : b[14]) : 
                    (mode[0] ? b[17] : b[11]);
    assign mb_1[0] = mode[1] ? (mode[0] ? b[13] : b[14]) : 
                    (mode[0] ? b[17] : b[3]);

    fplm2 fplm2_dut [2:0] (.ma, .mb, .Ea, .Eb, .Ecin, .Lcin, .is_ms_mult, .ma_1, .mb_1, .mp, .Ep_nb, .Ecout, .Lcout);

    bias_subtractor #(3) bias_sub_8 [2:0] (.Ep_nb, .Ep_nb_cout(Ecout), .Ep(Ep8), .Ep_cout(Ep8_cout));

    bias_subtractor #(8) bias_sub_16b (.Ep_nb({Ep_nb[2], Ep_nb[1], Ep_nb[0][2:1]}), .Ep_nb_cout(Ecout[2]), .Ep(Ep16b), .Ep_cout(Ep16b_cout));

    bias_subtractor #(5) bias_sub_16 (.Ep_nb({Ep_nb[2], Ep_nb[1][2:1]}), .Ep_nb_cout(Ecout[2]), .Ep(Ep16), .Ep_cout(Ep16_cout));
    
    bias_subtractor #(9) bias_sub_22 (.Ep_nb({Ep_nb[2], Ep_nb[1], Ep_nb[0]}), .Ep_nb_cout(Ecout[2]), .Ep(Ep22), .Ep_cout(Ep22_cout));

    assign p = mode[1] ? (mode[0] ? {(a[23] ^ b[23]), Ep22, mp[2], mp[1], mp[0], 2'b0} : 
                                {(a[23] ^ b[23]), Ep16b, mp[2], mp[1][3:1], 8'b0}) :
                        (mode[0] ? {(a[23] ^ b[23]), Ep16, mp[2], mp[1], mp[0][3:2], 8'b0} :
                                {(a[23] ^ b[23]), Ep8[2], mp[2], (a[15] ^ b[15]), Ep8[1], 
                                    mp[1], (a[7] ^ b[7]), Ep8[0], mp[0]});

endmodule