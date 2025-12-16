process DOWNLOAD_SRA {

    tag "${meta.sample}"
    label 'process_low'

    publishDir "${params.outdir}/fastq", mode: 'copy'

    conda "${projectDir}/envs/sra-tools.yml"

    input:
    tuple val(meta), val(sra_id)

    output:
    tuple val(meta), path("${sra_id}.fastq.gz")

    script:
    """
    echo "Downloading ${sra_id}"

    # Download single-end reads
    fasterq-dump ${sra_id} --threads ${task.cpus} --outdir .

    # SRA for this dataset ALWAYS produces ${sra_id}.fastq
    gzip ${sra_id}.fastq
    """
}
