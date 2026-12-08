`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] sample_valid;
    reg [15:0] sample;
    reg [0:0] marker;
    reg [15:0] block_id;
    reg [0:0] observe;
    reg [0:0] wire_ready;
    reg [0:0] receipt;
    reg [0:0] rejected;
    reg [15:0] receipt_block;
    reg [3:0] receipt_round;
    reg [0:0] row_reset;
    reg [0:0] row_sample_valid;
    reg [15:0] row_sample;
    reg [0:0] row_marker;
    reg [15:0] row_block_id;
    reg [0:0] row_observe;
    reg [0:0] row_wire_ready;
    reg [0:0] row_receipt;
    reg [0:0] row_rejected;
    reg [15:0] row_receipt_block;
    reg [3:0] row_receipt_round;

    reg clk = 0;
    always #5 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(block_id or observe) begin
        #0.001;
        $display("raw group=0 ns=%0d block_id=%0d observe=%0d", $time, block_id, observe);
    end
    always @(marker) begin
        #0.001;
        $display("raw group=1 ns=%0d marker=%0d", $time, marker);
    end
    always @(receipt) begin
        #0.001;
        $display("raw group=2 ns=%0d receipt=%0d rejected=%0d receipt_block=%0d receipt_round=%0d", $time, receipt, rejected, receipt_block, receipt_round);
    end
    always @(wire_ready or reset) begin
        #0.001;
        $display("raw group=3 ns=%0d wire_ready=%0d reset=%0d", $time, wire_ready, reset);
    end

    initial begin
        reset = 0;
        sample_valid = 0;
        sample = 0;
        marker = 0;
        block_id = 0;
        observe = 0;
        wire_ready = 0;
        receipt = 0;
        rejected = 0;
        receipt_block = 0;
        receipt_round = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_sample_valid,
                       row_sample,
                       row_marker,
                       row_block_id,
                       row_observe,
                       row_wire_ready,
                       row_receipt,
                       row_rejected,
                       row_receipt_block,
                       row_receipt_round);
            if (read_fields == 12) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            sample_valid = row_sample_valid;
            sample = row_sample;
            marker = row_marker;
            block_id = row_block_id;
            observe = row_observe;
            wire_ready = row_wire_ready;
            receipt = row_receipt;
            rejected = row_rejected;
            receipt_block = row_receipt_block;
            receipt_round = row_receipt_round;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
