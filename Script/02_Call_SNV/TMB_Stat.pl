#!/usr/bin/perl -w
use strict;

my ($in,$ot,$exonic_region)=@ARGV;

$exonic_region ||="35792924";

my (%exonic,%NonSyn,%APOBEC);
my %sample;
if (defined $ARGV[3]) {
    open my $ids, "<", $ARGV[3] or die $!;
    while (<$ids>) { chomp; s/\r$//; $sample{$_}=1 if length; }
}
my %idx;

if($in=/example/workspace/\.gz$/){open IN,"gunzip -cd <$in|" or die $!;}else{open IN,"<$in" or die $!;}
while (<IN>){
	chomp;
	if ($.==1) {
        my @h=split /\t/; @idx{@h}=(0..$#h);
        exists $idx{$_} or die "missing $_" for qw(Variant_Classification Tumor_Sample_Barcode contexts);
        next;
    }
	my ($Variant_Classification,$Tumor_Sample_Barcode,$contexts)=(split /\t/)[@idx{qw(Variant_Classification Tumor_Sample_Barcode contexts)}];
	die "sample outside manifest: $Tumor_Sample_Barcode" if defined $ARGV[3] && !exists $sample{$Tumor_Sample_Barcode};
    $exonic{$Tumor_Sample_Barcode}++;
	$NonSyn{$Tumor_Sample_Barcode}++ unless ($Variant_Classification eq "Silent");
	$APOBEC{$Tumor_Sample_Barcode}++ if ($contexts eq "APOBEC");
	$sample{$Tumor_Sample_Barcode}="";
}
close IN;

open OT,">$ot" or die $!;
print OT "CaseID\tNo_exonic_Mutations\tTMB_exonic\tNo_NonSyn\tTMB_NonSyn\tNo_APOBEC\tTMB_APOBEC\n";
foreach my $sample(sort keys %sample){
	my $No_exonic_Mutations=$exonic{$sample} // 0;
	my $No_NonSyn=$NonSyn{$sample} // 0;
	my $No_APOBEC=$APOBEC{$sample} // 0;
	my $TMB_exonic = ($No_exonic_Mutations/$exonic_region)*1000000;
	my $TMB_NonSyn = ($No_NonSyn/$exonic_region)*1000000;
	my $TMB_APOBEC = ($No_APOBEC/$exonic_region)*1000000;
	print OT "$sample\t$No_exonic_Mutations\t$TMB_exonic\t$No_NonSyn\t$TMB_NonSyn\t$No_APOBEC\t$TMB_APOBEC\n";
}
close OT;
exit;
