process HOMER_FIND_MOTIFS {

  tag "${bed.simpleName}"
  label 'process_medium'

  conda "${projectDir}/envs/homer.yml"
  publishDir "${params.outdir}/motifs/${bed.simpleName}", mode: 'copy'

  input:
  path bed

  output:
  path "knownResults.txt"
  path "homerResults.html"

  script:
  """
  set -euo pipefail

  HOMER_HOME="\$CONDA_PREFIX/share/homer"
  CFG="\$HOMER_HOME/configureHomer.pl"
  GENOME_DIR="\$HOMER_HOME/data/genomes/mm10"

  # install mm10 genome package if missing
  if [ ! -d "\$GENOME_DIR" ] || [ ! -s "\$GENOME_DIR/mm10.fa" ]; then
    echo "[HOMER] Installing mm10 into \$GENOME_DIR"
    perl "\$CFG" -install mm10
  fi

  findMotifsGenome.pl ${bed} mm10 . -size given -mask
  """
}
