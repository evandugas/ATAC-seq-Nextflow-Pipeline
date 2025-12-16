process BOWTIE2_BUILD {
    label 'process_high'
    conda "${projectDir}/envs/bowtie2_build.yml"

    publishDir "${params.outdir}/bowtie2_index", mode: 'copy'


    input:
    path genome_fa

    output:
    tuple val("bt2_index"), path("*.bt2"), emit: index

    script:
    """
    set -euo pipefail
    prefix="bt2_index"
    bowtie2-build --threads ${task.cpus} -q ${genome_fa} \$prefix   
    """
}
