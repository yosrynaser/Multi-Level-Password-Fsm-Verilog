module security_system_pro #(parameter TIMEOUT = 8) (
    input  wire       clk,
    input  wire       reset,
    input  wire       enter,      // submit password
    input  wire [7:0] password,
    input  wire       cmd_valid,  // submit command
    input  wire [1:0] cmd,
    output reg  [2:0] state,
    output reg        granted,
    output reg        denied,
    output wire       alarm
);
    localparam LOCKED = 3'd0, USER = 3'd1, ADMIN = 3'd2, SECURE = 3'd3, BLOCKED = 3'd4;
    localparam READ = 2'b00, CONFIG = 2'b01, ERASE = 2'b10, LOGOUT = 2'b11;
    localparam USER_PASS = 8'h3A, ADMIN_PASS = 8'hC5, SECURE_PASS = 8'h7E;

    reg [1:0] attempts;     // wrong passwords
    reg [1:0] violations;   // privilege escalation tries by USER
    reg [7:0] idle;         // session timeout counter

    assign alarm = (state == BLOCKED);

    // second password is accepted only from ADMIN level
    wire secure_ok = (password == SECURE_PASS) && (state == ADMIN || state == SECURE);

    always @(posedge clk) begin
        granted <= 0;
        denied  <= 0;
        if (reset) begin
            state <= LOCKED; attempts <= 0; violations <= 0; idle <= 0;
        end else if (state == BLOCKED) begin
            denied <= enter | cmd_valid;
        end else if (enter) begin
            idle <= 0;
            if (password == ADMIN_PASS) begin
                state <= ADMIN; attempts <= 0; granted <= 1;
            end else if (secure_ok) begin
                state <= SECURE; attempts <= 0; granted <= 1;
            end else if (password == USER_PASS) begin
                state <= USER; granted <= 1;   // does NOT clear attempts
            end else begin
                denied <= 1;
                if (attempts == 2) state <= BLOCKED;
                else attempts <= attempts + 1;
            end
        end else if (cmd_valid) begin
            idle <= 0;
            if (state == LOCKED)
                denied <= 1;
            else if (cmd == LOGOUT) begin
                granted <= 1; state <= LOCKED;
            end else if (state == USER) begin
                if (cmd == READ) granted <= 1;
                else begin
                    denied <= 1;
                    if (violations == 2) state <= BLOCKED;
                    else violations <= violations + 1;
                end
            end else if (state == ADMIN) begin
                if (cmd == ERASE) denied <= 1;   // needs second password
                else granted <= 1;
            end else begin                       // SECURE: one command only
                granted <= 1; state <= ADMIN;
            end
        end else if (state != LOCKED) begin
            if (idle == TIMEOUT - 1) begin state <= LOCKED; idle <= 0; end
            else idle <= idle + 1;
        end
    end
endmodule
