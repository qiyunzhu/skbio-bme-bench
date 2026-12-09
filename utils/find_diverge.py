#!/usr/bin/env python3
"""Identify the iteration where two BME-generated trees diverged.

Usage:
    python me.py tree1.nwk tree2.nwk input.dm

Output:
    k, diff

Notes:
    k is the index of taxon leading to divergence. Before inserting taxon k,
    the two trees are identical. After inserting taxon k, the two trees are
    distinct. k is in the range of [0, 1000).

"""

from sys import argv
from bisect import bisect_left

from skbio.tree import TreeNode
from skbio.stats.distance import DistanceMatrix


def main():
    t1 = TreeNode.read(argv[1])
    t2 = TreeNode.read(argv[2])

    dm = DistanceMatrix.read(argv[3])
    ids = dm.ids
    n = len(ids)

    # check if two trees with k + 1 taxa are distinct
    def distinct(k):
        ids_ = ids[:k + 1]
        t1_ = t1.shear(ids_)
        t2_ = t2.shear(ids_)
        t1_.unroot()
        t2_.unroot()
        return t1_.compare_rfd(t2_, rooted=False) > 0.0

    # identify k that leads to divergence
    k = bisect_left(range(n), True, key=distinct)

    if k == n:
        raise ValueError('Trees are identical.')
    assert distinct(k)
    assert not distinct(k - 1)

    ids = ids[:k + 1]
    t1.shear(ids, inplace=True)
    t2.shear(ids, inplace=True)
    t1.unroot()
    t2.unroot()

    pm1 = t1.cophenet(use_length=False)
    pm2 = t2.cophenet(use_length=False)

    D = dm.filter(ids).condensed_form()
    P1 = pm1.filter(ids).condensed_form()
    P2 = pm2.filter(ids).condensed_form()

    # calculate difference of balanced lengths
    diff = ((2 ** (1 - P1) - 2 ** (1 - P2)) * D).sum()

    print(k, diff, sep='\t')


if __name__ == '__main__':
    main()
