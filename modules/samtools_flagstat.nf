process SAMTOOLS_FLAGSTAT {

    label 'process_medium'
    conda "${projectDir}/envs/samtools.yml"

    publishDir "${params.outdir}/qc/flagstat", mode: 'copy'

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path("${meta.sample}.flagstat.txt")

    script:
    """
    samtools flagstat ${bam} > ${meta.sample}.flagstat.txt
    """
}
