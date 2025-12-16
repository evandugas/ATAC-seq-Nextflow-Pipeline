process BOWTIE2_ALIGN_SE {

    label 'process_high'
    conda "${projectDir}/envs/bowtie2.yml"

    publishDir "${params.outdir}/alignment", mode: 'copy'

    input:
    tuple val(meta), path(reads), val(prefix), path(idx_files)

    output:
    tuple val(meta), path("${meta.sample}.bam")

    script:
"""
bowtie2 -p ${task.cpus} -x ${prefix} -U ${reads} \
  | samtools view -@ ${task.cpus} -bS - \
  | samtools sort -@ ${task.cpus} -o ${meta.sample}.bam

samtools index ${meta.sample}.bam
"""
}
