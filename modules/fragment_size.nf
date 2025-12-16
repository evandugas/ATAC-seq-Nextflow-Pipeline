process FRAGMENT_SIZE {

    tag "${meta.sample}"
    label 'process_medium'

    conda "${projectDir}/envs/deeptools.yml"
    publishDir "${params.outdir}/qc/fragment_size", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    path "*.png"
    path "*.tsv"

    script:
    """
    bamPEFragmentSize \
      --bamfiles ${bam} \
      --histogram ${meta.sample}_fragment_size.png \
      --table ${meta.sample}_fragment_size.tsv \
      --maxFragmentLength 1000
    """
}
