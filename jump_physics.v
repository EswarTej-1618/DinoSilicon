module jump_physics (
    input clk,
    input btn_jump,
    input reset,
    output up
);

reg jumping  = 0;
reg [31:0] count = 0;
reg [31:0] t     = 0;
reg btn_prev     = 1;
parameter JUMP_LIMIT = 28;

assign up = jumping;

always @(posedge clk) begin

    // -- RESET at TOP LEVEL --
    if (reset == 1) begin
        jumping  <= 0;
        t        <= 0;
        count    <= 0;
        btn_prev <= 1;

    end else begin
        // Jump only on falling edge of button
        if (!jumping && btn_prev == 1 && btn_jump == 0) begin
            jumping <= 1;
            t       <= 0;
            count   <= 0;
        end

        btn_prev <= btn_jump;

        if (jumping) begin
            count <= count + 1;
            if (count >= 1562500) begin
                t     <= t + 1;
                count <= 0;
            end

            if (t > JUMP_LIMIT) begin
                jumping <= 0;
                t       <= 0;
                count   <= 0;
            end
        end
    end
end
endmodule