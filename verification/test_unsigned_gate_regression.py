#!/usr/bin/env python3
"""Standalone Z3 regression checks for the published threshold-based gate model.

This does not establish equivalence with the Idris intensity-based model.
"""
from z3 import BitVecVal, If, Or, Real, RealVal, Solver, ULT, sat, unsat


def gate(scope1, rtm):
    return If(Or(scope1 >= 250000, rtm >= RealVal('0.50')),
              BitVecVal(2, 2),
              If(Or(scope1 >= 50000, rtm >= RealVal('0.35')),
                 BitVecVal(1, 2), BitVecVal(0, 2)))


def assert_unsat(*constraints):
    solver = Solver()
    solver.add(*constraints)
    result = solver.check()
    assert result == unsat, f'Expected UNSAT, got {result}'


def test_monotonicity():
    s, r, s_up, r_up = Real('s'), Real('r'), Real('s_up'), Real('r_up')
    assert_unsat(s >= 0, r >= 0, s_up > s, ULT(gate(s_up, r), gate(s, r)))
    assert_unsat(s >= 0, r >= 0, r_up > r, ULT(gate(s, r_up), gate(s, r)))


def test_boundaries():
    s, r = Real('bs'), Real('br')
    assert_unsat(s == 250000, r == 0, gate(s, r) != 2)
    assert_unsat(s == 50000, r == 0, gate(s, r) != 1)
    assert_unsat(s == 0, r == RealVal('0.35'), gate(s, r) != 1)
    assert_unsat(s == 0, r == RealVal('0.50'), gate(s, r) != 2)
    assert_unsat(s >= 0, r >= 0, s < 50000, r < RealVal('0.35'), gate(s, r) != 0)
    assert_unsat(s >= 0, r >= 0, Or(s >= 250000, r >= RealVal('0.50')), gate(s, r) != 2)
    assert_unsat(s >= 0, r >= 0, s < 250000, r < RealVal('0.50'),
                 Or(s >= 50000, r >= RealVal('0.35')), gate(s, r) != 1)


def test_mutation_detected():
    s, s_up = Real('ms'), Real('ms_up')
    bad = lambda x: If(x >= 100, BitVecVal(0, 2), BitVecVal(1, 2))
    solver = Solver()
    solver.add(s >= 0, s_up > s, ULT(bad(s_up), bad(s)))
    assert solver.check() == sat


if __name__ == '__main__':
    for test in (test_monotonicity, test_boundaries, test_mutation_detected):
        test()
        print('PASS', test.__name__)
