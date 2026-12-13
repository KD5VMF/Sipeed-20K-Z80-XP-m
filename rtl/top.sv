module top(input clk,miso,uart_rx,output uart_tx,hdd_n,cs,sck,mosi,
 input ulpi_clk,ulpi_dir,ulpi_nxt,inout [7:0] ulpi_data,output ulpi_rst,ulpi_stp,
 output [2:0] tmds_d_p,tmds_d_n,output tmds_clk_p,tmds_clk_n);
 reg [23:0] startup=0;
 reg [1:0] div=0;
 wire reset=!startup[23];
 always @(posedge clk)begin
   if(reset)startup<=startup+1'b1;
   div<=div+1'b1;
 end
 wire ce=&div;
 wire [15:0] a;
 wire [7:0] dout,di;
 wire mreq,iorq,rd,wr;
 tv80s cpu(.reset_n(!reset),.clk(clk),.cen(ce),.wait_n(1'b1),.int_n(1'b1),.nmi_n(1'b1),.busrq_n(1'b1),
  .A(a),.di(di),.dout(dout),.mreq_n(mreq),.iorq_n(iorq),.rd_n(rd),.wr_n(wr));
 reg [7:0] memory[0:65535],q;
 initial $readmemh("ram.hex",memory);
 always @(posedge clk)begin
   q<=memory[a];
   if(ce && !mreq && !wr)memory[a]<=dout;
 end
 reg last=0;
 wire iord=!iorq && !rd, iowr=!iorq && !wr;
 always @(posedge clk)if(ce)last<=iord || iowr;
 wire take=ce && !last && iord,give=ce && !last && iowr;
 wire [7:0] diskq; wire [7:0] port=a[7:0];
 disk storage(clk,reset,take,give,port,dout,diskq,miso,cs,sck,mosi,hdd_n);
 wire send=give && port==1;
 // Port 2 is terminal control only. Keep ANSI bytes out of HDMI text RAM.
 wire serial_send=send || (give && port==2);
 wire [7:0] serialdata,usbdata;
 wire busy,got,usbvalid,txspace;
 serial debug(clk,uart_rx,serial_send,dout,uart_tx,busy,got,serialdata);
 reg [7:0] fifo[0:255],front;
 reg [7:0] head=0,tail=0;
 wire pending=head!=tail;
 wire space=(tail+8'd1)!=head;
 wire useusb=space && !got && usbvalid && !reset;
 always @(posedge clk)begin
   if((got || useusb) && space && !reset)begin fifo[tail]<=got ? serialdata : usbdata;tail<=tail+1'b1;end
   front<=fifo[head];
   if(take && port==1 && pending)head<=head+1'b1;
 end
 reg [7:0] saved;
 wire [7:0] ioq=port==0 ? {6'd0,!busy,pending} : port==1 ? front : diskq;
 always @(posedge clk)if(take)saved<=ioq;
 assign di=iorq ? q : last ? saved : ioq;
 usb_wrapper usb(.clk(clk),.rst_n(startup[22] || !reset),.data_o(usbdata),.rdav(usbvalid),.rden(useusb),
 .data_i(dout),.wrav(txspace),.wren(serial_send && txspace),.ulpi_rst(),.ulpi_clk(ulpi_clk),
 .ulpi_dir(ulpi_dir),.ulpi_nxt(ulpi_nxt),.ulpi_stp(ulpi_stp),.ulpi_data(ulpi_data));
 // Start video after 2.4 ms. Keep the CPU in reset for its full 311 ms.
 reg video_run=0;
 // F10 RESETB is active low. Release from 27 MHz even if PHY CLKOUT stops.
 assign ulpi_rst=video_run;
 always @(posedge clk) if(startup[16]) video_run<=1;
 terminal display(clk,video_run,tmds_d_p,tmds_d_n,tmds_clk_p,tmds_clk_n,send,dout);
endmodule
