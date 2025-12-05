
module version_checker (
    input clock,
    input reset,
    input [63:0] id_in1,
    input [63:0] id_in2,
    input [63:0] id_in3,                 
    input [7:0] opcode,
    output logic  [63:0] id_out,
    output logic done
);
    localparam [64:0] mismatch_indicator = 64'hABCDABCDABCDABCD; // reserved
    localparam [7:0] enc_cmov = 8'hCC; // reserved opcode for CMOV?
    logic check, is_cmov;

    always_comb begin
        is_cmov = (opcode == enc_cmov);
        if(is_cmov) begin
            check = (id_in1 == id_in2) && (id_in1 == id_in3);
        end else begin
            check = (id_in1 == id_in2); 
        end
    end

    always_ff @(posedge clock) begin
        if(reset) begin
            id_out <= 0;
            done <= 0;
        end else begin
            if (check) begin
                id_out <= id_in1;
            end else begin
                id_out <= mismatch_indicator;
            end
            done <= 1;
        end
    end

endmodule
