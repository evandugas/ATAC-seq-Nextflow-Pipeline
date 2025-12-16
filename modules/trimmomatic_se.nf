process TRIM_READS {

    tag "${meta.sample}"
    label 'process_low'

    publishDir "${params.outdir}/fastq_trimmed", mode: 'copy'

    conda "${projectDir}/envs/trimmomatic.yml"

    input:
    tuple val(meta), path(r1)

    output:
    tuple val(meta),
          path("${meta.sample}.trimmed.fastq.gz")

    script:
    """
    trimmomatic SE \
        -threads ${task.cpus} \
        ${r1} \
        ${meta.sample}.trimmed.fastq.gz \
        ILLUMINACLIP:${params.adapter_fa}:2:30:10 \
        LEADING:3 \
        TRAILING:3 \
        SLIDINGWINDOW:4:15 \
        MINLEN:36
    """
}
