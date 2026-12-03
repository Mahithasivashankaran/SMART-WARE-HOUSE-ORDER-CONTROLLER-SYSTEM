`timescale 1ns / 1ps

module top(
    input        clk,        
    input        btn_rst,    
    input        btn_step,   
    input  [7:0] sw,         
    output [3:0] led         
);
    localparam [19:0] DEBOUNCE_LIMIT = 20'd999_999;
    reg [7:0] sw_meta   = 8'd0, sw_sync   = 8'd0;
    reg       rst_meta  = 1'b0, rst_sync  = 1'b0;
    reg       step_meta = 1'b0, step_sync = 1'b0;
    always @(posedge clk)
     begin
    sw_meta   <= sw;        sw_sync   <= sw_meta;
    rst_meta  <= btn_rst;   rst_sync  <= rst_meta;
    step_meta <= btn_step;  step_sync <= step_meta;
    end
    reg [19:0] db_cnt      = 20'd0;
    reg        step_stable = 1'b0;
    always @(posedge clk) begin
        if (step_sync == step_stable)
        db_cnt <= 20'd0;
        else if (db_cnt == DEBOUNCE_LIMIT) begin
        step_stable <= step_sync;
        db_cnt      <= 20'd0;
        end else
        db_cnt <= db_cnt + 1'b1;
    end
    reg step_prev = 1'b0;
    always @(posedge clk)
        step_prev <= step_stable;
    wire en = step_stable & ~step_prev;
    fsm u_fsm (
        .clk(clk),
        .rst(rst_sync), .en(en),.order_received(sw_sync[0]),
        .stock_avail(sw_sync[1]),.stock_replenish(sw_sync[2]),.pick_done(sw_sync[3]),
   .item_match(sw_sync[4]),.label_correct(sw_sync[5]),
.dispatch_done(sw_sync[6]),.label_fixed(sw_sync[7]),
        .state(led)
    );
endmodule

