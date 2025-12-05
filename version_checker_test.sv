
module version_checker_tb;
    logic clock, reset;
    // wired into dut
    logic [63:0] id_in1, id_in2, id_in3;      
    logic [7:0] opcode;
    logic  [63:0] o_id, c_id;
    logic done;
    
    logic [63:0] expected;

    // Instantiate DUT
    version_checker dut (
        .clock(clock),
        .reset(reset),
        .id_in1    (id_in1),
        .id_in2   (id_in2),
        .id_in3  (id_in3),
        .opcode (opcode),
        .id_out   (o_id),
        .done (done)
    );

    always begin
        #(`CLOCK_PERIOD/2.0);
        clock = ~clock;
    end

    always @(posedge clock) begin
        #(`CLOCK_PERIOD*0.2);
        if (done && o_id !== expected) begin
            $display("Failed;");
            $display("  Expected %h, got %h", expected, o_id);
            $finish;
        end 
    end


task run_test(
    input logic [63:0] a, b, c,
    input logic [7:0] op,
    input logic [63:0] expected_id);
    begin
        id_in1 = a;
        id_in2 = b;
        id_in3 = c;
        opcode = op;
        expected = expected_id;
    end
endtask

task wait_until_done;
    forever begin : wait_loop
        @(posedge done);
        @(negedge clock);
        if (done) begin
            disable wait_until_done;
        end
    end
endtask

task passed;
    $display("Passed, Expected %h", expected);
endtask


initial begin
   
    // initialize 
    clock = 0;
    reset = 1;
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

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // id_in2 is posioned
    run_test(
        64'hABCDABCDABCD1010, 
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCD1010, 
        8'b0, 
        64'hABCDABCDABCDABCD
    );

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // Both ids are the same
    run_test(
        64'hABCDABCDABCD1010, 
        64'hABCDABCDABCD1010,
        64'hABCDABCDABCDABCD,
        8'b0, 
        64'hABCDABCDABCD1010
    );

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // Both ids are posioned 
    run_test(
        64'hABCDABCDABCDABCD,
        64'hABCDABCDABCDABCD,
        64'hABCDABCDABCDABCD,
        8'b0, 
        64'hABCDABCDABCDABCD
    );

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // cmov tests
    // All ids are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCD1011
    );

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // All ids are poisoned
    run_test(
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCDABCD, 
        64'hABCDABCDABCDABCD, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );

    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // id_in1 is different, id_in2 and id_in3 are the same
    run_test(
        64'hABCDABCDABCD1111, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );
    
    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;
    // id_in2 is different, id_in1 and id_in3 are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1111, 
        64'hABCDABCDABCD1011, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );
    
    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();
    
    reset = 1;
    clock = 0;

    // id_in3 is different, id_in1 and id_in2 are the same
    run_test(
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1011, 
        64'hABCDABCDABCD1111, 
        8'hCC, 
        64'hABCDABCDABCDABCD
    );
    
    @(negedge clock);
    reset = 0;
    wait_until_done();
    passed();

  
    $finish;
end

endmodule
