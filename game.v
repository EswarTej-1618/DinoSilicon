module game (
    input clk,
    input up,
    input [11:0] cactuses0, cactuses1, cactuses2, cactuses3,
    input cactus_sync,
    input reset,
    output [8:0] jump_chn,
    output reg game_over
);

reg [31:0] timeout = 0;
reg [2:0]  i = 0;
reg [8:0]  jump_chn_reg = 0;
reg        jump = 0;
reg        jump_invulnerability = 0;
reg [31:0] jump_coefficient = 0;
parameter  jump_length = 14;

assign jump_chn = jump_chn_reg;

reg [11:0] cactuses [0:3];
reg        start = 0;
reg        up_prev = 0;

always @(posedge clk) begin

    // -- RESET at TOP LEVEL outside everything --
    // Triggers when switch is HIGH (flipped up)
    if (reset == 1) begin
        start           <= 0;
        game_over       <= 1;
        jump            <= 0;
        jump_coefficient<= 0;
        jump_chn_reg    <= 0;
        timeout         <= 0;
        jump_invulnerability <= 0;
        up_prev         <= 0;

    end else begin

        // -- START GAME on first button press --
        if (start == 0 && up == 1 && up_prev == 0) begin
            start     <= 1;
            game_over <= 0;
        end

        // -- JUMP — rising edge, only when game active --
        if (jump == 0 && up == 1 && up_prev == 0 
            && start == 1 && game_over == 0) begin
            jump             <= 1;
            timeout          <= 0;
            jump_coefficient <= 0;
        end

        // -- Track previous up --
        up_prev <= up;

        // -- JUMP ARC --
        if (jump) begin
            timeout <= timeout + 1;

            if (timeout >= 1562500) begin
                jump_coefficient <= jump_coefficient + 1;
                timeout          <= 0;
            end

            jump_chn_reg <= (jump_length * jump_length) -
                            (jump_coefficient - jump_length) *
                            (jump_coefficient - jump_length);

            if (jump_coefficient >= jump_length * 2) begin
                jump             <= 0;
                jump_coefficient <= 0;
                jump_chn_reg     <= 0;
            end
        end

        // -- JUMP INVULNERABILITY --
        if (jump_chn_reg >= 32)
            jump_invulnerability <= 1;
        else
            jump_invulnerability <= 0;

        // -- CACTUS LOAD --
        cactuses[0] <= cactuses0;
        cactuses[1] <= cactuses1;
        cactuses[2] <= cactuses2;
        cactuses[3] <= cactuses3;

        // -- CACTUS COLLISION --
        if (start == 1 && game_over == 0 
            && !jump_invulnerability && !cactus_sync) begin
            for (i = 0; i < 4; i = i + 1) begin
                if ((1024 + 200 - cactuses[i] >= 400) &&
                    (1024 + 200 - cactuses[i] <= 500))
                    game_over <= 1;

                if ((1024 + 200 - cactuses[i] + 50 >= 400) &&
                    (1024 + 200 - cactuses[i] + 50 <= 500))
                    game_over <= 1;
            end
        end

    end
end
endmodule