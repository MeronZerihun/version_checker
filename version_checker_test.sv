
module version_checker_tb;

    // wired into dut
    logic [63:0] id_in1, id_in2, id_in3;      
    logic [7:0] opcode;
    logic  [63:0] o_id, c_id;
    
    logic correct;

    // Instantiate DUT
    version_checker dut (
        .id_in1    (id_in1),
        .id_in2   (id_in2),
        .id_in3  (id_in3),
        .opcode (opcode),
        .id_out   (o_id)
    );


task run_test(
    input logic [63:0] a, b, c,
    input logic [7:0] op,
    input logic [63:0] expected
);
    begin
        id_in1 = a;
        id_in2 = b;
        id_in3 = c;
        opcode = op;

        #1;
        if (o_id !== expected) begin
            $display("Failed;");
            $display("  Expected %h, got %h", expected, o_id);
            $finish;
        end else begin
            $display("Passed, Expected %h", expected);
        end
    end
endtask


initial begin
   
    // initialize to 0
    id_in1 = 0;
    id_in2 = 0;
    id_in3 = 0;
    opcode = 0;
    c_id   = 0;

    // Non-cmov tests
    // id_in1 is posioned
    run_test(
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCD1010, 
        64'hABCDABCDABCD1010, 
        8'b0, 
        64'hABCDABCDABCDABCD
    );

    // id_in2 is posioned
    run_test(
        64'hABCDABCDABCD1010, 
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCD1010, 
        8'b0, 
        64'hABCDABCDABCDABCD
    );

    // Both ids are the same
    run_test(
        64'hABCDABCDABCD1010, 
        64'hABCDABCDABCD1010,
        64'hABCDABCDABCDABCD,
        8'b0, 
        64'hABCDABCDABCD1010
    );

    // Both ids are posioned 
    run_test(
        64'hABCDABCDABCDABCD,
        64'hABCDABCDABCDABCD,
        64'hABCDABCDABCDABCD,
        8'b0, 
        64'hABCDABCDABCDABCD
    );

    // cmov tests
    // All ids are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCD1011
    );

    // All ids are poisoned
    run_test(
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCDABCD, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );

    // id_in1 is different, id_in2 and id_in3 are the same
    run_test(
        64'hABCDABCDABCD1111, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );

    // id_in2 is different, id_in1 and id_in3 are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1111, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );

    // id_in3 is different, id_in1 and id_in2 are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1111, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );

  
    $finish;
end

endmodule
