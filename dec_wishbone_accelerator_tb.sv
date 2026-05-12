module wishbone_accelerator_tb;
`include "wishbone_accelerator_tb_include.svh"
   
   // Clock and reset generation
   always #5 wb_clk <= ~wb_clk;
   initial #80 wb_rst <= 0;
   
// Test variables
integer i;                    // Loop counter - use 'integer' instead of 'int'
logic [31:0] dataIn0;
logic [31:0] dataIn1;          // Plain text data
logic [31:0] k0;
logic [31:0] k1;
logic [31:0] k2;
logic [31:0] k3;
logic startDec;

logic doneDec;
logic [31:0] V0;
logic [31:0] V1;

initial begin
    // Initialize variables
    dataIn0 = 32'hDFEDD11A;
    dataIn1 = 32'h175B36C3;
    k0 = 32'h00000001;
    k1 = 32'h00000001;
    k2 = 32'h00000001;
    k3 = 32'h00000001;
    $display("Test start *****************");
       
       // Wait for reset to be released
       #20; // Additional settling time
                       
           
       // Loop for 5 iterations, incrementing vin each time
       for (i = 0; i < 3 ; i = i + 1) begin
           $display("Iteration %0d:", i);
            startDec = 1;
            wb_write(32'h0, k0); 
            wb_write(32'h4, k1);
            wb_write(32'h8, k2);
            wb_write(32'hC, k3);
            wb_write(32'h28, dataIn0);
            wb_write(32'h2C, dataIn1);
            wb_write(32'h38, startDec);

            // read the doneEnc
            doneDec = 1'b0;
           while (doneDec != 1) begin
                wb_read(32'h3C);
                doneDec = wb_s2m_data;
            end    
           
             wb_read(32'h30);  // Read data_ready status
             V0 = wb_s2m_data;  // Capture read data from slave-to-master data bus
             wb_read(32'h34);  // Read data_ready status
             V1 = wb_s2m_data;  // Capture read data from slave-to-master data bus   
                
           // clear the startEnc signal 
//            #2 //small delay for calculation
           startDec = 0;
           wb_write(32'h38, startDec);
           

           dataIn0 = dataIn0 + 1;
           dataIn1 = dataIn1 + 1;

       end
       
       $display("Test complete **************");
       $finish;
   end
endmodule