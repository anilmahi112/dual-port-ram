`timescale 1ns/10ps

// Generic dual port RAM
// Write port and read port have separate clocks.
// Based on ram_dp_generic.v by Samuel B Powell (2019)

module ram_dp_generic #(
    parameter DataWidth  = 8,     // bits in one word
    parameter DataDepth  = 1024,  // number of words
    parameter AddrWidth  = 10,    // address bits
    parameter MaskEnable = 0,     // 1 = use write mask
    parameter InitFile   = "",    // hex file to load
    parameter InitValue  = 0,     // value used if there is no file
    parameter InitCount  = 0      // how many words to initialize
) (
    // write port
    input wire                 write_clk,
    input wire                 write_en,
    input wire [AddrWidth-1:0] write_addr,
    input wire [DataWidth-1:0] write_data,
    input wire [DataWidth-1:0] write_mask,  // 0 = write this bit

    // read port
    input wire                 read_clk,
    input wire                 read_en,
    input wire [AddrWidth-1:0] read_addr,
    output reg [DataWidth-1:0] read_data
);

    // memory array
    reg [DataWidth-1:0] mem [0:DataDepth-1];

    integer i;

    // load the memory at the start
    initial begin
        if (InitCount > 0) begin
            if (InitFile != "") begin
                $readmemh(InitFile, mem, 0, InitCount-1);
            end
            else begin
                for (i = 0; i < InitCount && i < DataDepth; i = i + 1) begin
                    mem[i] = InitValue;
                end
            end
            read_data = mem[0];  // output starts with the first word
        end
    end

    // write logic
    always @(posedge write_clk) begin
        if (write_en) begin
            if (MaskEnable == 0) begin
                mem[write_addr] <= write_data;
            end
            else begin
                // keep old bits where mask is 1, take new bits where mask is 0
                // note: this may not become block RAM in synthesis
                mem[write_addr] <= (mem[write_addr] & write_mask) | (write_data & ~write_mask);
            end
        end
    end

    // read logic
    always @(posedge read_clk) begin
        if (read_en) begin
            read_data <= mem[read_addr];
        end
    end

endmodule
