module wishbone_accelerator_tb;
`include "wishbone_accelerator_tb_include.svh"
   
   // Clock and reset generation
   always #5 wb_clk <= ~wb_clk;
   initial #80 wb_rst <= 0;
   
// Test variables
integer i;                    // Loop counter - use 'integer' instead of 'int'
logic [31:0] vin_0;
logic [31:0] vin_1;          // Plain text data
logic [31:0] k0;
logic [31:0] k1;
logic [31:0] k2;
logic [31:0] k3;
logic startEnc;

logic doneEnc;
logic [31:0] dataOut0;
logic [31:0] dataOut1;

initial begin
    // Initialize variables
    vin_0 = 32'h12345678;
    vin_1 = 32'h87654321;
    k0 = 32'h00000001;
    k1 = 32'h00000001;
    k2 = 32'h00000001;
    k3 = 32'h00000001;
    $display("Test start *****************");
       
       // Wait for reset to be released
       #20; // Additional settling time
                       
           
       // Loop for 5 iterations, incrementing vin each time
       for (i = 0; i < 5; i = i + 1) begin
           $display("Iteration %0d:", i);
            startEnc = 1;
            wb_write(32'h0, k0); 
            wb_write(32'h4, k1);
            wb_write(32'h8, k2);
            wb_write(32'hC, k3);
            wb_write(32'h10, vin_0);
            wb_write(32'h14, vin_1);
            wb_write(32'h20, startEnc);

            // read the doneEnc
            doneEnc = 1'b0;
           while (doneEnc != 1) begin
                wb_read(32'h24);
                doneEnc = wb_s2m_data;
            end    
           
             wb_read(32'h18);  // Read data_ready status
             dataOut0 = wb_s2m_data;  // Capture read data from slave-to-master data bus
             wb_read(32'h1C);  // Read data_ready status
             dataOut1 = wb_s2m_data;  // Capture read data from slave-to-master data bus   
                
           // clear the startEnc signal 
//            #2 //small delay for calculation
           startEnc = 0;
           wb_write(32'h20, startEnc);
           

           vin_0 = vin_0 + 1;
           vin_1 = vin_1 + 1;

       end
       
       $display("Test complete **************");
       $finish;
   end
endmodule