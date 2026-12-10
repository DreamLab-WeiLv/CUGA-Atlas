import csv
import gzip
import sys
from collections import Counter
import pysam

bed, source, output, fasta = sys.argv[1:]
mapped = {}
with open(bed) as handle:
    for line in handle:
        chrom, left, right, key, _, strand = line.rstrip().split("\t")
        mapped[key] = (chrom, int(left), int(right), strand)

def opener(name):
    return gzip.open if name.endswith(".gz") else open

counts = Counter()
with pysam.FastaFile(fasta) as ref, opener(source)(source,"rt") as inp, opener(output)(output,"wt") as out, open(output+".rejected.tsv","w") as reject:
    rows = csv.DictReader(inp, delimiter="\t")
    writer = csv.DictWriter(out, fieldnames=rows.fieldnames, delimiter="\t", lineterminator="\n")
    writer.writeheader()
    print("sample","source_locus","reason",sep="\t",file=reject)
    for row in rows:
        start, end = int(row["Start_Position"]), int(row["End_Position"])
        key = f'{row["NCBI_Build"]}_{row["Chromosome"]}:{start}-{end}'
        reason = None
        if key not in mapped:
            reason = "unmapped"
        else:
            chrom,left,right,strand = mapped[key]
            fields = [k for k in ("Reference_Allele","Tumor_Seq_Allele1","Tumor_Seq_Allele2") if k in row]
            if any(set(row[k].upper()) - set("ACGT-") for k in fields):
                reason = "unsupported_allele"
            elif right-left != end-start+1:
                reason = "span_changed"
            elif row["Reference_Allele"] == "-" and (end-start != 1 or strand == "-"):
                reason = "insertion_anchor_requires_review"
            else:
                if strand == "-":
                    for k in fields:
                        row[k] = row[k].upper().translate(str.maketrans("ACGT","TGCA"))[::-1]
                if row["Reference_Allele"] != "-" and ref.fetch(chrom,left,right).upper() != row["Reference_Allele"].upper():
                    reason = "reference_mismatch"
        if reason:
            counts[reason] += 1
            print(row["Tumor_Sample_Barcode"],key,reason,sep="\t",file=reject)
            continue
        row.update(NCBI_Build="hg19", Chromosome=chrom, Start_Position=left+1, End_Position=right)
        writer.writerow(row)
        counts["accepted"] += 1
print(dict(counts), file=sys.stderr)
