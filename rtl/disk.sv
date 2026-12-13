// Four 8 MiB drives. One 128-byte CP/M record occupies a quarter-sector.
// Reads always fetch a complete sector. Commit requires the matching recent read.
module disk(input clk,reset,rd,wr,input [7:0] port,d,output [7:0] q,
 input miso,output cs,sck,mosi,led_n);
 reg [1:0] drive=0;
 reg [8:0] track=0;
 reg [6:0] sector=0,ptr=0;
 reg [7:0] data[0:511],outbyte,cpuq;
 wire [8:0] ix; wire [8:0] atbyte={sector[1:0],ptr};
 wire [7:0] rx,status;
 wire fill;
 reg req=0,writing=0,mounted=0,valid=0,err=0;
 reg [15:0] block=0;
 wire [15:0] nextblock={drive,track,sector[6:2]};
 reg [7:0] header=0;
 reg [63:0] magic=0;
 reg [2:0] state=0;
 reg [23:0] startup=0;
 wire failed=err || status[7];
 assign q=port==15 ? cpuq : failed ? 8'hff : state==3 ? 8'h00 : 8'h01;
 wire do_write=wr && port==15 && state==3 && valid;
 always @(posedge clk) begin
   cpuq<=data[atbyte];
   outbyte<=data[ix];
   if(fill || do_write)data[fill ? ix : atbyte]<=fill ? rx : d;
 end
 sd_rw controller(clk,miso,req,writing,outbyte,{16'h00c0,block},cs,sck,mosi,status,ix,rx,fill);
 hdd_led #(.HOLD(2160000),.BIT(22)) light(clk,reset,req,failed,led_n);
 reg [7:0] count=0;
 always @(posedge clk)begin
   if(wr)case(port)
    10:drive<=d[1:0];
    11:track[7:0]<=d;
    12:track[8]<=d[0];
    13:sector<=d[6:0];
   endcase
   if(rd && port==15 || do_write)ptr<=ptr+1'b1;
   if(do_write)count<=count+1'b1;
   if(fill && ix<8)magic<={magic[55:0],rx};
   if(fill && ix==8)header<=rx;
   if(!reset && !failed)case(state)
    0:if(status==64)begin req<=1;state<=1;end
    1:if(status==65)begin
        req<=0;
        if(magic!="FIGZ80V1" || header!={6'b0,block[15:14]})err<=1;
        else if(block[15:14]==3)begin mounted<=1;state<=2;end
        else begin block<=block+16'h4000;state<=0;end
      end
    2:if(status==64)state<=3;
    3:if(wr && port==14)begin
        if(d==1 || (d==2 && valid && count==128 && block==nextblock && track!=0 && mounted))begin
          writing<=d==2;block<=nextblock;ptr<=0;req<=1;state<=4;valid<=0;count<=0;
        end else err<=1;
      end
    4:if(status==65)begin req<=0;valid<=!writing;state<=2;end
   endcase
 end
endmodule
