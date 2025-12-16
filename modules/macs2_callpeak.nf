process MACS2_CALLPEAK {

    tag "${meta.sample}"
    label 'process_medium'

    conda "${projectDir}/envs/macs2.yml"
    publishDir "${params.outdir}/peaks", mode: 'copy'

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path("${meta.sample}_peaks.narrowPeak")

    script:
    """
    macs2 callpeak \
        -t ${bam} \
        -f BAM \
        -g mm \
        --nomodel \
        --shift -100 \
        --extsize 200 \
        --keep-dup auto \
        -q 0.05 \
        -n ${meta.sample}

    # Ensure chr prefix
    sed 's/^/chr/' ${meta.sample}_peaks.narrowPeak \
      | sed 's/^chrchr/chr/' \
      > ${meta.sample}_peaks.tmp.narrowPeak

    # Remove invalid intervals (CRITICAL)
    awk 'BEGIN{OFS="\\t"} \$3 > \$2' \
      ${meta.sample}_peaks.tmp.narrowPeak \
      > ${meta.sample}_peaks.narrowPeak
    """
}
