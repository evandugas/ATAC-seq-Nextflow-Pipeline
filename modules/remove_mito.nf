process REMOVE_MITO {

    tag "${meta.sample}"
    label 'process_low'

    conda "${projectDir}/envs/samtools.yml"

    publishDir "${params.outdir}/filtered", mode: 'copy'

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path("${meta.sample}.noMT.bam")

    script:
    """
    # Remove mitochondrial reads SAFELY (preserve header)
    samtools view -h ${bam} \
      | awk 'BEGIN {OFS="\\t"} /^@/ {print; next} !(\$3=="chrM" || \$3=="MT") {print}' \
      | samtools view -b - > ${meta.sample}.noMT.bam

    samtools index ${meta.sample}.noMT.bam
    """
}
