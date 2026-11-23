module top (
    input wire        clk,
    input wire        rst,
    // outputs
    output wire [7:0] led
);

    localparam BITS = 8;
    localparam LOG2DELAY = 21;

    reg [BITS+LOG2DELAY-1:0] counter = 0;
    reg [BITS-1:0] shift = 0;
    reg count_edge = 0;

    wire [BITS-1:0] product;
    CC_MULT #(.A_WIDTH(8), .B_WIDTH(8), .P_WIDTH(BITS)) mult (
        .A({4'bxxxx, counter[28:25]}),
        .B({4'bxxxx, counter[24:21]}),
        .P(product)
    );

    always @(posedge clk) begin
        counter <= counter + 1;

        if (counter[21] != count_edge) begin
            shift <= product;
            count_edge <= counter[21];
        end
    end

    assign led = ~shift;

endmodule
