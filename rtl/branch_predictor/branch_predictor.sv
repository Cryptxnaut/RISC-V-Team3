module branch_predictor #(
    parameter BUFFER_SIZE = 256,  // Number of entries in the prediction buffer
    parameter INDEX_BITS = 8      // log2(BUFFER_SIZE)
)(
    input  logic        clk,
    input  logic        rst,
    
    // Fetch stage - make prediction
    input  logic [31:0] PC_F,              // Current PC in fetch stage
    output logic        predict_taken_F,    // Prediction: 1=taken, 0=not taken
    
    // Execute stage - update prediction
    input  logic        is_branch_E,        // Is this instruction a branch?
    input  logic [31:0] PC_E,              // PC of branch in execute stage
    input  logic        branch_taken_E,     // Actual branch outcome
    input  logic        branch_resolved_E   // Branch has been resolved (update predictor)
);

    // 2-bit saturating counter states:
    // 00 - Strongly Not Taken
    // 01 - Weakly Not Taken
    // 10 - Weakly Taken
    // 11 - Strongly Taken
    // Prediction: taken if counter >= 2 (bit[1] == 1)
    
    logic [1:0] prediction_table [0:BUFFER_SIZE-1];
    
    // Index calculation - use lower bits of PC (excluding bottom 2 bits for alignment)
    logic [INDEX_BITS-1:0] fetch_index;
    logic [INDEX_BITS-1:0] execute_index;
    
    assign fetch_index = PC_F[INDEX_BITS+1:2];
    assign execute_index = PC_E[INDEX_BITS+1:2];
    
    // Make prediction based on MSB of 2-bit counter
    assign predict_taken_F = prediction_table[fetch_index][1];
    
    // Initialize prediction table to weakly not taken (01)
    integer i;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < BUFFER_SIZE; i = i + 1) begin
                prediction_table[i] <= 2'b01;  // Initialize to weakly not taken
            end
        end else if (branch_resolved_E && is_branch_E) begin
            // Update prediction based on actual outcome
            case (prediction_table[execute_index])
                2'b00: begin  // Strongly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b01;  // Move to Weakly Not Taken
                    // else stay in Strongly Not Taken
                end
                
                2'b01: begin  // Weakly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b10;  // Move to Weakly Taken
                    else
                        prediction_table[execute_index] <= 2'b00;  // Move to Strongly Not Taken
                end
                
                2'b10: begin  // Weakly Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b11;  // Move to Strongly Taken
                    else
                        prediction_table[execute_index] <= 2'b01;  // Move to Weakly Not Taken
                end
                
                2'b11: begin  // Strongly Taken
                    if (!branch_taken_E)
                        prediction_table[execute_index] <= 2'b10;  // Move to Weakly Taken
                    // else stay in Strongly Taken
                end
            endcase
        end
    end
    
    // Optional: Statistics for debugging/analysis
    `ifdef BRANCH_PRED_STATS
    integer total_predictions;
    integer correct_predictions;
    integer mispredictions;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            total_predictions <= 0;
            correct_predictions <= 0;
            mispredictions <= 0;
        end else if (branch_resolved_E && is_branch_E) begin
            total_predictions <= total_predictions + 1;
            if (prediction_table[execute_index][1] == branch_taken_E) begin
                correct_predictions <= correct_predictions + 1;
            end else begin
                mispredictions <= mispredictions + 1;
            end
        end
    end
    
    // Print statistics periodically
    always @(posedge clk) begin
        if (total_predictions > 0 && total_predictions % 1000 == 0) begin
            $display("[Branch Predictor] Total: %0d, Correct: %0d, Accuracy: %0d%%",
                     total_predictions, correct_predictions, 
                     (correct_predictions * 100) / total_predictions);
        end
    end
    `endif

endmodule
