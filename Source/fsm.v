 `timescale 1ns / 1ps



module fsm(
    input clk,
    input rst,
    input en,
    input order_received,
    input stock_avail,
    input stock_replenish,
    input pick_done,
    input item_match,
    input label_correct,
    input dispatch_done,
    input label_fixed,
    output reg [3 :0]state
);
    reg[3:0]next_state;
    localparam idle=4'b0000,
    stock_check=4'b0001,
    pick=4'b0010,
    hold=4'b0011,
    item_verify=4'b0100,
    label_check=4'b0101,
    dispatch=4'b0110,
    relabel=4'b0111;
     always@(posedge clk )
        begin
        if(rst)
        state<=idle;
        else if(en)
        state<=next_state;
    end
    always@(*)
    begin
    next_state=state;
    case(state)
    idle:
    begin
    if(order_received)
    next_state=stock_check;
    end
    stock_check:
    begin
    if(stock_avail)
    next_state=pick;
    else
    next_state=hold;
    end
    hold:
    begin
    if(stock_replenish)
    next_state=stock_check;
    end
    pick:
    begin
    if(pick_done)
    next_state=item_verify;
    end
    item_verify:
    begin 
    if(item_match)
    next_state=label_check;
    else
    next_state=pick;
    end
    label_check:
    begin 
    if(label_correct)
    next_state=dispatch;
    else
    next_state=relabel;
    end
    relabel:
    begin
    if(label_fixed)
    next_state=label_check;
    end
    dispatch:
    begin
    if(dispatch_done)
    next_state=idle;
    end
    default:
    next_state=idle;
endcase
end
endmodule