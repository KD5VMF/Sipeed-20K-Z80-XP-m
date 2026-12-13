// Independent 115200 8N1 console on the debugger. No flow control.
module serial(input clk,rx,input send,input [7:0] data,output tx,busy,output reg strobe=0,output reg [7:0] received=0);
 reg [9:0] frame=1023;
 reg [7:0] timer=0,delay=0,shift=0;
 reg [3:0] bits=0,phase=0;
 reg [2:0] sync=7;
 assign tx=frame[0];
 assign busy=bits!=0;
 always @(posedge clk)begin
   if(send && !busy)begin frame<={1'b1,data,1'b0};timer<=233;bits<=10;end
   else if(busy)begin
    if(timer==0)begin timer<=233;frame<={1'b1,frame[9:1]};bits<=bits-1'b1;end
    else timer<=timer-1'b1;
   end
   sync<={sync[1:0],rx};strobe<=0;
   if(phase==0)begin if(!sync[2])begin phase<=1;delay<=116;end end
   else if(delay!=0)delay<=delay-1'b1;
   else begin
    delay<=233;
    if(phase==1)phase<=sync[2] ? 0 : 2;
    else if(phase<10)begin shift<={sync[2],shift[7:1]};phase<=phase+1'b1;end
    else begin phase<=0;strobe<=sync[2];received<=shift;end
   end
 end
endmodule
