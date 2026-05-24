"""
SEMINAR 2 - Z3Py Solution
Course Selection + Wedding Seating exercises
Run with: python3 seminar2.py
"""

from z3 import *

# ============================================================
# EXERCISE 1: Course Selection
# ============================================================
print("=" * 60)
print("EXERCISE 1: Course Selection")
print("=" * 60)

CS_Modeling   = Bool('CS_Modeling')
Physics       = Bool('Physics')
Chemistry     = Bool('Chemistry')
Verification  = Bool('Verification')
Discrete_Math = Bool('Discrete_Math')
Statistics    = Bool('Statistics')

# Base constraints
base_constraints = [
    Or(CS_Modeling, Physics, Chemistry),       # Must take one of these
    Implies(CS_Modeling, Discrete_Math),        # CS Modeling => Discrete Math
    Implies(Verification, CS_Modeling),         # Verification => CS Modeling
    Implies(Physics, Statistics),               # Physics => Statistics
    Implies(Chemistry, Statistics),             # Chemistry => Statistics
    Not(And(Statistics, Discrete_Math)),        # Stats and Discrete Math conflict
    Not(And(CS_Modeling, Physics)),             # CS Modeling and Physics conflict
    Not(And(Verification, Chemistry)),          # Verification and Chemistry conflict
]

# Q1: Is it possible to take Verification AND all prerequisites?
print("\nQ1: Can we take Verification (+ CS Modeling + Discrete Math)?")
s = Solver()
s.add(base_constraints)
s.add(Verification)
result = s.check()
print(f"  Result: {result}")
if result == sat:
    m = s.model()
    for v in [CS_Modeling, Physics, Chemistry, Verification, Discrete_Math, Statistics]:
        print(f"    {v}: {m[v]}")
else:
    print("  UNSAT - impossible!")

# Q2: Is it possible to take Physics AND Discrete Math?
print("\nQ2: Can we take Physics AND Discrete Math?")
s2 = Solver()
s2.add(base_constraints)
s2.add(Physics)
s2.add(Discrete_Math)
result2 = s2.check()
print(f"  Result: {result2}")
if result2 == sat:
    m2 = s2.model()
    for v in [CS_Modeling, Physics, Chemistry, Verification, Discrete_Math, Statistics]:
        print(f"    {v}: {m2[v]}")
else:
    print("  UNSAT - impossible! (Physics=>Statistics, Statistics conflicts with Discrete_Math)")


# ============================================================
# EXERCISE 2: Wedding Seating
# ============================================================
print("\n" + "=" * 60)
print("EXERCISE 2: Wedding Seating")
print("=" * 60)
print("Chairs: left=0, middle=1, right=2")
print("Constraints:")
print("  1. Alice NOT next to Charlie")
print("  2. Alice NOT on leftmost chair")
print("  3. Bob NOT to the right of Charlie")

seat_A = Int('seat_A')
seat_B = Int('seat_B')
seat_C = Int('seat_C')

s3 = Solver()

# Valid chair indices
s3.add(And(seat_A >= 0, seat_A <= 2))
s3.add(And(seat_B >= 0, seat_B <= 2))
s3.add(And(seat_C >= 0, seat_C <= 2))

# All distinct
s3.add(Distinct(seat_A, seat_B, seat_C))

# Constraint 1: Alice NOT next to Charlie (|seat_A - seat_C| != 1)
s3.add(Not(Or(seat_A - seat_C == 1, seat_C - seat_A == 1)))

# Constraint 2: Alice NOT on leftmost chair
s3.add(seat_A != 0)

# Constraint 3: Bob NOT to the right of Charlie
s3.add(Not(seat_B > seat_C))

result3 = s3.check()
print(f"\nResult: {result3}")
if result3 == sat:
    m3 = s3.model()
    chairs = ['left', 'middle', 'right']
    a = m3[seat_A].as_long()
    b = m3[seat_B].as_long()
    c = m3[seat_C].as_long()
    print(f"  Alice:   {chairs[a]} (chair {a})")
    print(f"  Bob:     {chairs[b]} (chair {b})")
    print(f"  Charlie: {chairs[c]} (chair {c})")
else:
    print("  UNSAT - no valid seating exists!")