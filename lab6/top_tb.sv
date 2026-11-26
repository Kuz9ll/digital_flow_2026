`define SDF_TEST

typedef enum {
  Add             = 3'b000,
  Sub             = 3'b001,
  LeftShift       = 3'b010,
  RightShiftLogic = 3'b011,
  And             = 3'b100,
  Or              = 3'b101,
  Xor             = 3'b110
} OpCode;

module top_tb ();

    parameter int PERIOD = 10;

    logic rst_n;
    logic [63:0]alu_A;

    logic [63:0] alu_B;
    logic [2:0]alu_op;
    logic mem_en;
    logic mem_wen;
    logic mem_ren;
    logic [5:0] mem_addr;
    logic [63:0] mem_out;

    logic clk = 0;
    always #PERIOD clk = !clk;

    top top_dut (
        .clk(clk),
        .rst_n(rst_n),
        .alu_A(alu_A),
        .alu_B(alu_B),
        .alu_op(alu_op),
        .mem_en(mem_en),
        .mem_wen(mem_wen),
        .mem_ren(mem_ren),
        .mem_addr(mem_addr),
        .mem_out(mem_out)
    );

task write_data();
    input logic [63:0] alu_A_i;
    input logic [63:0] alu_B_i;
    input OpCode alu_op_i;
    input logic [5:0] mem_addr_i;

    @(posedge clk);
    alu_A='0;
    alu_B='0;
    mem_addr='0;
    mem_wen='0;   
    mem_ren='0;   
    alu_op='0;

    @(negedge clk);
    alu_A=alu_A_i;
    alu_B=alu_B_i;
    alu_op=alu_op_i;
    mem_addr=mem_addr_i;

    @(posedge clk);
    mem_wen=1'b1; 

    @(posedge clk);
    alu_A='0;
    alu_B='0;
    mem_addr='0;
    mem_wen='0;
    mem_ren='0;   
    alu_op='0;
endtask : write_data


task read_data();
    input logic [5:0] mem_addr_i;

    @(posedge clk);
    mem_addr='0;
    mem_wen='0;   
    mem_ren='0;   

    @(posedge clk);
    mem_addr=mem_addr_i;

    @(posedge clk);
    mem_ren=1'b1; 

    @(posedge clk);
    mem_addr='0;
    mem_wen='0;
    mem_ren='0;   
endtask : read_data


	initial begin 
	$sdf_annotate("/home/p.kuzmin/labs_2025/CIS_flow/lab6/data/netlist/top.sdf", top_tb.top_dut,, "sdf.log", "TYPICAL");
	end

    initial begin
        mem_en='1;
        rst_n=0; #20
        rst_n=1; #20

        write_data('d5, 'd3 ,Add, 'd10);
        read_data('d10);

        repeat (100) @(posedge clk);
        $finish;
    end
endmodule
