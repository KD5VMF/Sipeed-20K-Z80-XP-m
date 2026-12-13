module sd_rw(input clk,miso,req,write,input [7:0] ob,input [31:0] lba,output cs,sck,mosi,
 output reg [7:0] status=64, output reg [8:0] ix=0,output reg [7:0] rx=0,output reg fill=0);
 reg [7:0] ram[0:2097151];
 initial $readmemh("testdisk.hex",ram);
 wire [20:0] addr={lba[15:14],lba[9:0],ix};
 reg phase=0;reg [8:0] pos=0;
 always @(posedge clk)begin
  fill<=0;
  if(!req)begin status<=64;pos<=0;phase<=0;end
  else if(status!=65)begin
    if(lba[31:16]!=192 || lba[13:10]!=0)$fatal(1,"bad disk %h",lba);
    ix<=pos;phase<=!phase;status<=0;
    if(phase)begin
      if(write)ram[addr]<=ob;
      else begin rx<=ram[addr];fill<=1;end
      if(ix==511)status<=65;else pos<=pos+1;
    end
  end
 end
endmodule
module tb;
 reg clk=0;
 always #1 clk=!clk;
 top dut(.clk(clk),.uart_rx(1'b1));
 integer n=0,step=0;
 reg [7:0] input_char=0;
 initial begin
  repeat(5)@(negedge clk);
  dut.startup=24'h7ffff0;
 end
 always @(posedge clk)begin
   n<=n+1;
   if(dut.serial_send)begin
     $write("%c",dut.dout);$fflush();
     if(dut.dout==62)$finish;
   end
   if(dut.storage.err)$fatal(1,"disk %h %h",dut.storage.magic,dut.storage.header);
   if(n==180000000)$fatal(1,"timeout");
 end
endmodule
