// Register address definitions (matching accelerator_regs.sv)
`define k0          8'h00
`define k1          8'h04
`define k2          8'h08
`define k3          8'h0C
`define vin0        8'h10
`define vin1        8'h14
`define dataout_0   8'h18
`define dataout_1   8'h1C
`define start_enc   8'h20
`define done_enc    8'h24
`define datain_0    8'h28   // Alias for vin0 (backward compatibility)
`define datain_1    8'h2C   // Alias for vin1 (backward compatibility)
`define vout0       8'h30
`define vout1       8'h34
`define start_dec   8'h38
`define done_dec    8'h3C

module wishbone_accelerator_tb;
`include "wishbone_accelerator_tb_include.svh"
   
   // Clock and reset generation
   always #5 wb_clk <= ~wb_clk;
   initial #80 wb_rst <= 0;
   
// Test variables
integer i;                    // Loop counter
logic [31:0] plaintext0;      // Original plaintext
logic [31:0] plaintext1;
logic [31:0] k0, k1, k2, k3;  // Key values
logic [31:0] encrypted0;      // Encrypted results
logic [31:0] encrypted1;
logic [31:0] decrypted0;      // Decrypted results  
logic [31:0] decrypted1;
logic startEnc, startDec;     // Control signals
logic doneEnc, doneDec;       // Status signals

initial begin
    // Initialize test data
    plaintext0 = 32'h12345678;
    plaintext1 = 32'h87654321;
    k0 = 32'h00000001;
    k1 = 32'h00000001;
    k2 = 32'h00000001;
    k3 = 32'h00000001;
    
    $display("TEA Encryption/Decryption Test");
    $display("==============================");
    $display("Key: 0x%08X 0x%08X 0x%08X 0x%08X", k0, k1, k2, k3);
       
    // Wait for reset to be released
    #20;
    
    // Write key once (shared for both operations)
    wb_write(`k0, k0);
    wb_write(`k1, k1);
    wb_write(`k2, k2);
    wb_write(`k3, k3);
    
    // Loop for 3 iterations
    for (i = 0; i < 3; i = i + 1) begin
        $display("\nIteration %0d:", i);
        $display("Original: 0x%08X 0x%08X", plaintext0, plaintext1);
        
        // ===== ENCRYPTION TEST =====
        $display("--- Starting Encryption ---");
        
        // Write plaintext data using shared input registers
        wb_write(`vin0, plaintext0);     // Can also use `datain_0
        wb_write(`vin1, plaintext1);     // Can also use `datain_1
        
        // Start encryption
        startEnc = 1;
        wb_write(`start_enc, startEnc);
        
        // Poll for encryption completion
        doneEnc = 1'b0;
        while (doneEnc != 1) begin
            wb_read(`done_enc);
            doneEnc = wb_s2m_data;
        end
        
        // Read encrypted results
        wb_read(`dataout_0);
        encrypted0 = wb_s2m_data;
        wb_read(`dataout_1);
        encrypted1 = wb_s2m_data;
        
        $display("Encrypted: 0x%08X 0x%08X", encrypted0, encrypted1);
        
        // Clear start encryption signal
        startEnc = 0;
        wb_write(`start_enc, startEnc);
        
        #10; // Small delay between operations
        
        // ===== DECRYPTION TEST =====
        $display("--- Starting Decryption ---");
        
        // Write encrypted data for decryption (using same shared input registers)
        wb_write(`vin0, encrypted0);     // Can also use `datain_0
        wb_write(`vin1, encrypted1);     // Can also use `datain_1
        
        // Start decryption
        startDec = 1;
        wb_write(`start_dec, startDec);
        
        // Poll for decryption completion
        doneDec = 1'b0;
        while (doneDec != 1) begin
            wb_read(`done_dec);
            doneDec = wb_s2m_data;
        end
        
        // Read decrypted results
        wb_read(`vout0);
        decrypted0 = wb_s2m_data;
        wb_read(`vout1);
        decrypted1 = wb_s2m_data;
        
        $display("Decrypted: 0x%08X 0x%08X", decrypted0, decrypted1);
        
        // Clear start decryption signal
        startDec = 0;
        wb_write(`start_dec, startDec);
        
        // Verify encryption/decryption worked correctly
        if (decrypted0 == plaintext0 && decrypted1 == plaintext1) begin
            $display("✓ PASS - Decryption matches original plaintext");
        end else begin
            $display("✗ FAIL - Decryption does not match original");
            $display("  Expected: 0x%08X 0x%08X", plaintext0, plaintext1);
            $display("  Got:      0x%08X 0x%08X", decrypted0, decrypted1);
        end
        
        // Update test data for next iteration
        plaintext0 = plaintext0 + 1;
        plaintext1 = plaintext1 + 1;
        
        #20; // Delay before next iteration
    end
    
    $display("\n==============================");
    $display("Test complete - All iterations finished");
    $display("==============================");
    $finish;
end

// Additional test for encryption-only
task test_encryption_only();
    logic [31:0] test_plain0, test_plain1;
    logic [31:0] test_encrypted0, test_encrypted1;
    
    begin
        $display("\n--- Encryption-Only Test ---");
        test_plain0 = 32'hDEADBEEF;
        test_plain1 = 32'hCAFEBABE;
        
        // Write test data
        wb_write(`vin0, test_plain0);
        wb_write(`vin1, test_plain1);
        
        // Start encryption
        wb_write(`start_enc, 1);
        
        // Wait for completion
        do begin
            wb_read(`done_enc);
        end while (wb_s2m_data == 0);
        
        // Read results
        wb_read(`dataout_0);
        test_encrypted0 = wb_s2m_data;
        wb_read(`dataout_1);
        test_encrypted1 = wb_s2m_data;
        
        $display("Enc-Only: 0x%08X 0x%08X → 0x%08X 0x%08X", 
                 test_plain0, test_plain1, test_encrypted0, test_encrypted1);
        
        // Clear start
        wb_write(`start_enc, 0);
    end
endtask

// Additional test for decryption-only  
task test_decryption_only();
    logic [31:0] test_cipher0, test_cipher1;
    logic [31:0] test_decrypted0, test_decrypted1;
    
    begin
        $display("\n--- Decryption-Only Test ---");
        test_cipher0 = 32'hDFEDD11A;  // Your original test data
        test_cipher1 = 32'h175B36C3;
        
        // Write encrypted data
        wb_write(`vin0, test_cipher0);    // Using shared input
        wb_write(`vin1, test_cipher1);
        
        // Start decryption
        wb_write(`start_dec, 1);
        
        // Wait for completion
        do begin
            wb_read(`done_dec);
        end while (wb_s2m_data == 0);
        
        // Read results
        wb_read(`vout0);
        test_decrypted0 = wb_s2m_data;
        wb_read(`vout1);
        test_decrypted1 = wb_s2m_data;
        
        $display("Dec-Only: 0x%08X 0x%08X → 0x%08X 0x%08X", 
                 test_cipher0, test_cipher1, test_decrypted0, test_decrypted1);
        
        // Clear start
        wb_write(`start_dec, 0);
    end
endtask

endmodule