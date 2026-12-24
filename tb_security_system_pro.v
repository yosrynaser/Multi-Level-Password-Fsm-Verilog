`timescale 1ns/1ns
module tb_security_system_pro;
    reg clk = 0, reset = 1, enter = 0, cmd_valid = 0;
    reg [7:0] password = 0;
    reg [1:0] cmd = 0;
    wire [2:0] state;
    wire granted, denied, alarm;
    integer errors = 0;

    localparam LOCKED = 3'd0, USER = 3'd1, ADMIN = 3'd2, SECURE = 3'd3, BLOCKED = 3'd4;
    localparam READ = 2'b00, CONFIG = 2'b01, ERASE = 2'b10, LOGOUT = 2'b11;

    security_system_pro dut (.clk(clk), .reset(reset), .enter(enter), .password(password),
        .cmd_valid(cmd_valid), .cmd(cmd), .state(state), .granted(granted),
        .denied(denied), .alarm(alarm));

    always #5 clk = ~clk;

    task check(input exp_granted, input [2:0] exp_state);
        begin
            @(posedge clk); #1;
            if (granted !== exp_granted || denied !== !exp_granted || state !== exp_state) begin
                errors = errors + 1;
                $display("FAIL at %0t: granted=%b denied=%b state=%0d", $time, granted, denied, state);
            end else
                $display("PASS at %0t: granted=%b state=%0d", $time, granted, state);
            @(negedge clk); enter = 0; cmd_valid = 0;
        end
    endtask

    task login(input [7:0] p, input ok, input [2:0] s);
        begin password = p; enter = 1; check(ok, s); end
    endtask

    task command(input [1:0] c, input ok, input [2:0] s);
        begin cmd = c; cmd_valid = 1; check(ok, s); end
    endtask

    task do_reset;
        begin reset = 1; @(negedge clk); reset = 0; end
    endtask

    initial begin
        @(negedge clk); do_reset;
        $display("--- Privilege levels and escalation ---");
        command(READ,   0, LOCKED);
        login(8'h3A,    1, USER);
        command(READ,   1, USER);
        command(CONFIG, 0, USER);
        command(ERASE,  0, USER);
        login(8'h7E,    0, USER);     // skip ADMIN level
        login(8'hC5,    1, ADMIN);
        command(CONFIG, 1, ADMIN);
        command(ERASE,  0, ADMIN);    // needs second password
        login(8'h7E,    1, SECURE);
        command(ERASE,  1, ADMIN);
        command(ERASE,  0, ADMIN);    // permission used once
        command(LOGOUT, 1, LOCKED);
        command(CONFIG, 0, LOCKED);

        $display("--- Session timeout ---");
        login(8'hC5,    1, ADMIN);
        repeat (8) @(posedge clk); #1;
        if (state !== LOCKED) begin errors = errors + 1; $display("FAIL: no timeout"); end
        else $display("PASS: session timed out");
        @(negedge clk);

        $display("--- Brute force with user login trick ---");
        do_reset;
        login(8'h11, 0, LOCKED);
        login(8'h22, 0, LOCKED);
        login(8'h3A, 1, USER);        // must not clear the counter
        login(8'h33, 0, BLOCKED);
        login(8'hC5, 0, BLOCKED);

        $display("--- Repeated escalation ---");
        do_reset;
        login(8'h3A,    1, USER);
        command(CONFIG, 0, USER);
        command(ERASE,  0, USER);
        command(CONFIG, 0, BLOCKED);
        if (alarm !== 1) begin errors = errors + 1; $display("FAIL: no alarm"); end

        $display("Errors = %0d", errors);
        $stop;
    end
endmodule
