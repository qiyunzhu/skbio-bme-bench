#!/bin/bash
# Test the consistency between scikit-bio and FastME outputs.

taxa=$1
reps=$2

fastme=fastme-2.1.6.4/src/fastme

key=${taxa%000}k

# keep 1k results for further analysis; discard 10k results to save space
if [[ "$key" == "1k" ]]; then
  mkdir -p $key
fi

outfile=$key.tsv

for s in $(seq 0 $((reps - 1))); do
  # sample sequences
  seqtk sample -s$s silva.aln $taxa > $s.aln

  # calculate distance matrix
  python utils/calc_pdist.py $s.aln $s.phy

  # scikit-bio
  # Note: branch lengths
  python utils/run_skbio.py $s.phy $s.skbio.nwk

  # FastME
  python utils/phylip_sq.py $s.phy input.phy
  $fastme -T 4 -i input.phy -m B -w B -o $s.fastme.nwk
  rm input.phy
  rm input.phy_fastme_stat.txt

  # Compare
  python utils/bme_compare.py $s.skbio.nwk $s.fastme.nwk $s.phy >> $outfile

  rm $s.aln
  if [[ "$key" == "1k" ]]; then
    mv $s.phy $s.skbio.nwk $s.fastme.nwk $key/
    gzip $key/$s.phy
  else
    rm $s.phy $s.skbio.nwk $s.fastme.nwk
  fi

done
