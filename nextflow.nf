$HOSTNAME = ""
params.outdir = 'results'  


if (!params.genome){params.genome = ""} 
if (!params.annotation){params.annotation = ""} 
if (!params.bam){params.bam = ""} 
if (!params.groups_file){params.groups_file = ""} 
if (!params.compare_file){params.compare_file = ""} 

g_0_0_g_2 = file(params.genome, type: 'any')
g_1_1_g_2 = file(params.annotation, type: 'any')
if (params.bam){
   Channel.fromPath(params.bam, type: 'any').map{ file -> tuple(file.baseName, file) }.set{g_3_0_g_4}
} else {
	g_3_0_g_4 = Channel.empty()
}
g_7_1_g_6 = file(params.groups_file, type: 'any')
g_8_2_g_6 = file(params.compare_file, type: 'any')

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 8
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process Build_Reference_IRFinder {

input:
 path genome
 path annotation

output:
 path "IRFinder_Reference/"  ,emit:g_2_reference01_g_4 

container "quay.io/viascientific/irfinder:1.0.0"

script:
"""
mkdir IRFinder_Reference
mv $genome IRFinder_Reference/genome.fa
mv $annotation IRFinder_Reference/transcripts.gtf

IRFinder BuildRefProcess -r IRFinder_Reference
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 8
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process IRFinder_BAM {

input:
 tuple val(name), file(bam)
 path reference

output:
 path "${name}_IR.txt"  ,emit:g_4_txtFile00_g_6 

container "quay.io/viascientific/irfinder:1.0.0"

script:
"""
IRFinder BAM -r $reference -d $name $bam

cp $name/IRFinder-IR-nondir.txt ${name}_IR.txt
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process prepare_comparisons {

input:
 path input
 path groups
 path comparisons

output:
 path "*"  ,emit:g_6_inputDir00_g_10 

container 'python'

script:
"""
prepare_comparisons.py --groups ${groups} --comparisons ${comparisons}
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 8
}
//* platform
//* platform
//* autofill

process IRFinder_Diff {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${comparison}_diff$/) "IRFinder/$filename"}
input:
 path comparison

output:
 path "${comparison}_diff"  ,emit:g_10_inputDir00 

container "quay.io/viascientific/irfinder:1.0.0"

script:
"""
IRFinder Diff -g:control ${comparison}/controls/*_IR.txt -g:treatment ${comparison}/treatments/*_IR.txt
mv diff ${comparison}_diff
"""
}


workflow {


Build_Reference_IRFinder(g_0_0_g_2,g_1_1_g_2)
g_2_reference01_g_4 = Build_Reference_IRFinder.out.g_2_reference01_g_4


IRFinder_BAM(g_3_0_g_4,g_2_reference01_g_4)
g_4_txtFile00_g_6 = IRFinder_BAM.out.g_4_txtFile00_g_6


prepare_comparisons(g_4_txtFile00_g_6.collect(),g_7_1_g_6,g_8_2_g_6)
g_6_inputDir00_g_10 = prepare_comparisons.out.g_6_inputDir00_g_10


IRFinder_Diff(g_6_inputDir00_g_10.flatten())
g_10_inputDir00 = IRFinder_Diff.out.g_10_inputDir00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
