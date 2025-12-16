process HOMER_ANNOTATE_PEAKS {

  tag "${bed.simpleName}"
  label 'process_medium'

  conda "${projectDir}/envs/homer.yml"
  publishDir "${params.outdir}/annotation", mode: 'copy'

  input:
  path bed

  output:
  path "${bed.simpleName}_annotation.txt"

  script:
  """
  set -euo pipefail

  HOMER_HOME="\$CONDA_PREFIX/share/homer"
  CFG="\$HOMER_HOME/configureHomer.pl"
  GENOME_DIR="\$HOMER_HOME/data/genomes/mm10"

  # install mm10 annotation if missing
  if [ ! -s "\$GENOME_DIR/mm10.tss" ] || [ ! -s "\$GENOME_DIR/mm10.annotation" ]; then
    echo "[HOMER] Installing mm10 into \$GENOME_DIR"
    perl "\$CFG" -install mm10
  fi

  annotatePeaks.pl ${bed} mm10 > ${bed.simpleName}_annotation.txt
  """
}
