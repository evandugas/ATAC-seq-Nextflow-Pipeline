process SAMTOOLS_INDEX {

    label 'process_low'
    conda "${projectDir}/envs/samtools.yml"

    publishDir "${params.outdir}/bam/indexed", mode: 'copy'

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta),
          path(bam),
          path("${bam}.bai")

    script:
    """
    samtools index ${bam}
    """
}
