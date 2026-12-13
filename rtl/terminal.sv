module terminal (
    input  wire       clk,
    input  wire       rst_n,
    output wire [2:0] tmds_d_p,
    output wire [2:0] tmds_d_n,
    output wire       tmds_clk_p,
    output wire       tmds_clk_n,
 input send,input [7:0] ch);
    wire fclk, lock, pclk;

    rPLL #(
        .FCLKIN("27"), .DEVICE("GW2A-18C"),
        .IDIV_SEL(3),
        .FBDIV_SEL(54),
        .ODIV_SEL(2),
        .DYN_IDIV_SEL("false"), .DYN_FBDIV_SEL("false"), .DYN_ODIV_SEL("false"),
        .CLKFB_SEL("internal"), .DYN_SDIV_SEL(2)
    ) pll (
        .CLKIN(clk), .CLKFB(1'b0), .RESET(~rst_n), .RESET_P(1'b0),
        .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0),
        .CLKOUT(fclk), .LOCK(lock), .CLKOUTP(), .CLKOUTD(), .CLKOUTD3()
    );

    CLKDIV #(.DIV_MODE("5")) div5 (.HCLKIN(fclk), .RESETN(lock), .CALIB(1'b0), .CLKOUT(pclk));

    // reset released two pixel clocks after lock
    reg [1:0] rst_sync = 2'b00;
    always @(posedge pclk or negedge lock)
        if (!lock) rst_sync <= 2'b00;
        else       rst_sync <= {rst_sync[0], 1'b1};
    wire hdmi_rst_n = rst_sync[1];
 reg [10:0] x=0;
 reg [9:0] y=0;
 reg [5:0] frames=0;
 reg [7:0] cells[0:4095],font[0:2047],code,glyph;
 initial $readmemh("font.hex",font);
 reg [4:0] base=0,row=0;
 reg [6:0] col=0;
 reg [12:0] clear=4096;
 reg [11:0] pos=0;
 wire [4:0] physical=base+row;
 task newline;
 begin
   if(row<24)row<=row+1'b1;
   else begin base<=base+1'b1;pos<={physical+5'd1,7'd0};clear<=80;end
 end endtask
 always @(posedge clk)begin
   if(clear!=0)begin cells[pos]<=32;pos<=pos+1'b1;clear<=clear-1'b1;end
   else if(send)case(ch)
     8:if(col!=0)col<=col-1'b1;
     9:if(col<72)col<={col[6:3]+4'd1,3'd0};
     10:newline();
     12:begin clear<=4096;pos<=0;row<=0;col<=0;base<=0;end
     13:col<=0;
     default:if(ch>=32 && ch<127)begin
       cells[{physical,col}]<=ch;
       if(col==79)begin col<=0;newline();end else col<=col+1'b1;
     end
   endcase
 end
 reg [16:0] m=0,s=0;
 reg [4:0] scroll=0,cy=0;
 reg [6:0] cx=0;
 wire [9:0] yy=y-60;
 wire [4:0] line=yy/24;
 wire [4:0] scan=(yy%24)/3;
 reg [2:0] sr;
 reg [10:0] x0,px;
 reg [9:0] y0,py;
 reg cursor,blink;
 always @(posedge pclk)begin
  if(!hdmi_rst_n)begin x<=0;y<=0;frames<=0;end
  else if(x==1649)begin x<=0;if(y==749)begin y<=0;frames<=frames+1'b1;end else y<=y+1'b1;end
  else x<=x+1'b1;
  m<={base,row,col};s<=m;
  if(x==0 && y==721){scroll,cy,cx}<=s;
  code<=cells[{scroll+line,x[10:4]}];sr<=scan[2:0];
  glyph<=font[{code,sr}];
  cursor<=line==cy && x[10:4]==cx && scan==7 && frames[4];blink<=cursor;
  x0<=x;px<=x0;y0<=y;py<=y0;
 end
 wire [23:0] rgb=py>=60 && py<660 && (blink || glyph[7-px[3:1]]) ? 24'h24ff52 : 24'd0;
 wire [39:0] sym;
 for(genvar k=0;k<3;k=k+1) begin
   wire [7:0] intensity=rgb[k*8+:8];
   tmds encoder(pclk,!hdmi_rst_n,px<1280 && py<720,
       k==0 ? {py>=725 && py<730,px>=1390 && px<1430} : 2'b00,
       intensity,sym[10*k+:10]);
 end
    assign sym[39:30] = 10'b0000011111;     // TMDS clock lane

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : lane
            wire q;
            OSER10 s (
                .Q(q), .PCLK(pclk), .FCLK(fclk), .RESET(1'b0),
                .D0(sym[10*i+0]), .D1(sym[10*i+1]), .D2(sym[10*i+2]), .D3(sym[10*i+3]), .D4(sym[10*i+4]),
                .D5(sym[10*i+5]), .D6(sym[10*i+6]), .D7(sym[10*i+7]), .D8(sym[10*i+8]), .D9(sym[10*i+9])
            );
            if (i < 3) begin : d
                TLVDS_OBUF b (.I(q), .O(tmds_d_p[i]), .OB(tmds_d_n[i]));
            end else begin : c
                TLVDS_OBUF b (.I(q), .O(tmds_clk_p), .OB(tmds_clk_n));
            end
        end
    endgenerate


endmodule
