// Computes the bias subtraction for exponent multiplication

module bias_subtractor (
    input logic [1:0] mode,
    input logic [2:0] Ep_nb [2:0],
    input logic Ep_nb_cout [2:0],
    output logic [2:0] Ep [2:0],
    output logic Ep_cout [2:0]
);

    always_comb begin
        case (mode)
            2'b01: begin
                {Ep_cout[2], Ep[2], Ep[1], Ep[0]} = {Ep_nb_cout[2], 
                    Ep_nb[2], Ep_nb[1], Ep_nb[0]} - 10'b0011110000;
                Ep_cout[1:0] = Ep_nb_cout[1:0];
            end
            2'b10: begin
                {Ep_cout[2], Ep[2], Ep[1], Ep[0]} = {Ep_nb_cout[2], 
                    Ep_nb[2], Ep_nb[1], Ep_nb[0]} - 10'b0011111110;
                Ep_cout[1:0] = Ep_nb_cout[1:0];
            end
            2'b11: begin
                {Ep_cout[2], Ep[2], Ep[1], Ep[0]} = {Ep_nb_cout[2], 
                    Ep_nb[2], Ep_nb[1], Ep_nb[0]} - 10'b0011111111;
                Ep_cout[1:0] = Ep_nb_cout[1:0];
            end
            default: begin
                {Ep_cout[2], Ep[2]} = {Ep_nb_cout[2], Ep_nb[2]} - 4'b0011;
                {Ep_cout[1], Ep[1]} = {Ep_nb_cout[1], Ep_nb[1]} - 4'b0011;
                {Ep_cout[0], Ep[0]} = {Ep_nb_cout[0], Ep_nb[0]} - 4'b0011;
            end
        endcase
    end

endmodule