// Computes the bias subtraction for exponent multiplication

module bias_subtractor (
    input logic [1:0] mode,
    input logic [2:0] Ep_nb [2:0],
    input logic Ep_nb_cout [2:0],
    output logic [2:0] Ep [2:0],
    output logic Ep_cout [2:0]
);

    logic [9:0] Ebias9;
    logic [8:0] Ep9;
    logic       Ep9_cout;
    logic [2:0] Ep3 [2:0];
    logic       Ep3_cout [2:0];
    logic       is9;

    assign is9 = |mode;

    genvar i;                               
    generate
        for (i = 0; i < 3; i = i + 1) begin : exp_sub_3bit
            assign {Ep3_cout[i], Ep3[i]} = {Ep_nb_cout[i], Ep_nb[i]} - 4'b0011;
        end
    endgenerate

    assign Ebias9 = {6'b001111, (mode[1] ? {3'b111, mode[0]} : 4'b0000)};

    assign {Ep9_cout, Ep9} = {Ep_nb_cout[2], Ep_nb[2], Ep_nb[1], Ep_nb[0]} - Ebias9;

    assign Ep[2] = is9 ? Ep9[8:6] : Ep3[2];
    assign Ep[1] = is9 ? Ep9[5:3] : Ep3[1];
    assign Ep[0] = is9 ? Ep9[2:0] : Ep3[0];

    assign Ep_cout[2] = is9 ? 1'b0 : Ep3_cout[2];
    assign Ep_cout[1] = is9 ? 1'b0 : Ep3_cout[1];
    assign Ep_cout[0] = is9 ? 1'b0 : Ep3_cout[0];

endmodule