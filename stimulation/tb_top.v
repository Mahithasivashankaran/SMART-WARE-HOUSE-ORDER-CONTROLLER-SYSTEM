
`timescale 1ns / 1ps

module tb_fsm;

    reg clk;
    reg rst;
    reg en;

    reg order_received;
    reg stock_avail;
    reg stock_replenish;
    reg pick_done;
    reg item_match;
    reg label_correct;
    reg dispatch_done;
    reg label_fixed;

    wire [3:0] state;

    // DUT Instantiation
    fsm uut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .order_received(order_received),
        .stock_avail(stock_avail),
        .stock_replenish(stock_replenish),
        .pick_done(pick_done),
        .item_match(item_match),
        .label_correct(label_correct),
        .dispatch_done(dispatch_done),
        .label_fixed(label_fixed),
        .state(state)
    );

    // Clock Generation
    always #5 clk = ~clk;

    initial begin

        // Initial Conditions
        clk = 0;
        rst = 1;
        en = 0;

        order_received  = 0;
        stock_avail     = 0;
        stock_replenish = 0;
        pick_done       = 0;
        item_match      = 0;
        label_correct   = 0;
        dispatch_done   = 0;
        label_fixed     = 0;

        // Reset
        #10 rst = 0;

        // IDLE -> STOCK_CHECK
        #10;
        en = 1;
        order_received = 1;

        // STOCK_CHECK -> PICK
        #10;
        order_received = 0;
        stock_avail = 1;

        // PICK -> ITEM_VERIFY
        #10;
        stock_avail = 0;
        pick_done = 1;

        // ITEM_VERIFY -> LABEL_CHECK
        #10;
        pick_done = 0;
        item_match = 1;

        // LABEL_CHECK -> DISPATCH
        #10;
        item_match = 0;
        label_correct = 1;

        // DISPATCH -> IDLE
        #10;
        label_correct = 0;
        dispatch_done = 1;

        // IDLE -> STOCK_CHECK
        #10;
        dispatch_done = 0;
        order_received = 1;

        // STOCK_CHECK -> HOLD
        #10;
        order_received = 0;
        stock_avail = 0;

        // HOLD -> STOCK_CHECK
        #10;
        stock_replenish = 1;

        // STOCK_CHECK -> PICK
        #10;
        stock_replenish = 0;
        stock_avail = 1;

        // PICK -> ITEM_VERIFY
        #10;
        stock_avail = 0;
        pick_done = 1;

        // ITEM_VERIFY -> PICK (Item Mismatch)
        #10;
        pick_done = 0;
        item_match = 0;

        // PICK -> ITEM_VERIFY
        #10;
        pick_done = 1;

        // ITEM_VERIFY -> LABEL_CHECK
        #10;
        pick_done = 0;
        item_match = 1;

        // LABEL_CHECK -> RELABEL
        #10;
        item_match = 0;
        label_correct = 0;

        // RELABEL -> LABEL_CHECK
        #10;
        label_fixed = 1;

        // LABEL_CHECK -> DISPATCH
        #10;
        label_fixed = 0;
        label_correct = 1;

        // DISPATCH remains (Dispatch incomplete)
        #10;
        label_correct = 0;
        dispatch_done = 0;

        // DISPATCH -> IDLE
        #10;
        dispatch_done = 1;

        #10;
        en = 0;

        #20;
        $finish;

    end

    // Display State Information
    initial begin
        $monitor("Time=%0t | Reset=%b | Enable=%b | State=%b",
                  $time, rst, en, state);
    end

endmodule
