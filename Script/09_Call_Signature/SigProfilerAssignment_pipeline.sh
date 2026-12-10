### first run SigProfilerExtractor, then run SigProfilerAssignment to get cosmic signature
#!/bin/bash

module load anaconda/4.12.0
conda activate /example/workspace/.conda/envs/Sigpro
python run_assignment.py

sig_numbers=(0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)  

base_signatures_path="/example/workspace/projects/analysis/Signature/SigProfilerExtractor/Study_SBS96_output_500/SBS96/All_Solutions/SBS96_%d_Signatures/Signatures/SBS96_S%d_Signatures.txt" 
base_output_path="./operator/SBS96_sig%d_cosmic"

for num in "${sig_numbers[@]}"; do
    signatures=$(printf "$base_signatures_path" $num $num)
    output=$(printf "$base_output_path" $num)
    

    echo "====================================="
    echo "Run：sig_Num=$num, output=$output"
    echo "====================================="
    
    python sig_decompose.py "$output" "$signatures"
    
    if [ $? -eq 0 ]; then
        echo "✅ sig_Num$num succssed"
    else
        echo "❌ sig_Num $num failed"

    fi
done

echo "🎉 All completed!"


