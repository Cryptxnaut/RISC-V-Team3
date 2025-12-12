module branch_predictor #(
    parameter BUFFER_SIZE = 256,  //number of entries in the prediction buffer
    parameter INDEX_BITS = 8    //log2(BUFFER_SIZE)
)(
    input  logic clk,
    input  logic rst,
    
    //Fetch stage - make prediction
    input  logic [31:0] PC_F,       //current PC in fetch stage
    output logic predict_taken_F,    //prediction so 1=taken, 0=not taken
    
    // Execute stage - update prediction
    input  logic        is_branch_E,        //is this instruction a branch?
    input  logic [31:0] PC_E,         //PC of branch in execute stage
    input  logic        branch_taken_E,     //actual branch outcome
    input  logic        branch_resolved_E   //branch has been resolved (update predictor)
);

    // 2-bit counter states
    // 00 - Strongly Not Taken
    // 01 - Weakly Not Taken
    // 10 - Weakly Taken
    // 11 - Strongly Taken
    // Prediction is taken if counter >= 2 so(bit[1] == 1)

    //check Computer Architecture a quantitative approach3.3
    logic [1:0] prediction_table [0:BUFFER_SIZE-1];
    
    //index calculation use lower bits of PC
    //not bottom 2  as for assignment
    logic [INDEX_BITS-1:0] fetch_index;
    logic [INDEX_BITS-1:0] execute_index;
    
    assign fetch_index = PC_F[INDEX_BITS+1:2];
    assign execute_index = PC_E[INDEX_BITS+1:2];
    
    //make prediction based on MSB of 2bit counter
    assign predict_taken_F = prediction_table[fetch_index][1];
    
    //initialize prediction table to weakly not taken (01)
    integer i;
    always_ff @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < BUFFER_SIZE; i = i + 1) begin
                prediction_table[i] = 2'b01; //use blocking assignment in reset
            end
        end 
        else if (branch_resolved_E && is_branch_E) begin
            //update prediction based on actual outcome
            case (prediction_table[execute_index])
                2'b00: begin  //strongly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b01;  //move to Weakly Not Taken
                    //else stay in Strongly Not Taken
                end
                
                2'b01: begin  //weakly Not Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b10;  //move to Weakly Taken
                    else
                        prediction_table[execute_index] <= 2'b00; //move to Strongly Not Taken
                end
                
                2'b10: begin //weakly Taken
                    if (branch_taken_E)
                        prediction_table[execute_index] <= 2'b11; //move to Strongly Taken
                    else
                        prediction_table[execute_index] <= 2'b01; //move to Weakly Not Taken
                end
                
                2'b11: begin // Strongly Taken
                    if (!branch_taken_E)
                        prediction_table[execute_index] <= 2'b10; //move to Weakly Taken
                    //else stay in Strongly Taken
                end
            endcase
        end
    end
    
endmodule
