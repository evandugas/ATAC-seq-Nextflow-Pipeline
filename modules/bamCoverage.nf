process BAM_COVERAGE {

    tag "${meta.id}"
    label 'process_medium'
    conda "${projectDir}/envs/deeptools.yml"

    publishDir "${params.outdir}/deeptools/bigwig", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("${meta.id}.bw")

    script:
    """
    bamCoverage \
      --bam ${bam} \
      --outFileName ${meta.id}.bw \
      --binSize 25 \
      --normalizeUsing RPGC \
      --effectiveGenomeSize ${params.effective_genome_size} \
      --extendReads 150 \
      --numberOfProcessors ${task.cpus}
    """
}
