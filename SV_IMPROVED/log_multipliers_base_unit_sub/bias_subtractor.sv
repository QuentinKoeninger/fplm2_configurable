// Computes the bias subtraction for exponent multiplication

module bias_subtractor #(parameter WIDTH=3) (
    input logic [WIDTH-1:0] Ep_nb,
    input logic Ep_nb_cout,
    output logic [WIDTH-1:0] Ep,
    output logic Ep_cout
);

    assign {Ep_cout, Ep} = {Ep_nb_cout, Ep_nb} - {2'b0, {(WIDTH-1){1'b1}}};

endmodule