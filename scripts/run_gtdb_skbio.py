#!/usr/bin/env python3
"""Run BME on a distance matrix and record time.

Usage:
    python me.py input.phy output.nwk

"""

from sys import argv
from time import perf_counter
from skbio import DistanceMatrix
from skbio.tree import bme


kwargs = dict(format='phylip_dm', layout='lower', verify=False)


def main():
    dm = DistanceMatrix.read(argv[1], **kwargs):
    start = perf_counter()
    tree = bme(dm, neg_as_zero=False)
    runtime = perf_counter() - start
    print('{:.6f}'.format(runtime))
    tree.write(argv[2])


if __name__ == '__main__':
    main()
