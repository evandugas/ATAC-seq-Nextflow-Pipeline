process REMOVE_DUPES {
    label 'process_medium'
    conda "${projectDir}/envs/samtools.yml"

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path("${meta.sample}.dedup.bam")

    script:
    """
    samtools markdup -r ${bam} ${meta.sample}.dedup.bam
    """
}
