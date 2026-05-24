; ============================================================
; SEMINAR 2 - Z3 SMT2 Solution
; Course Selection + Wedding Seating exercises
; ============================================================
 
; ---- Test your Z3 installation (should output unsat) ----
; (declare-const p Bool)
; (assert (and p (not p)))
; (check-sat)
 
 
; ============================================================
; EXERCISE 1: Course Selection (ex-s2.stmt2 style)
; ============================================================
; Courses: CS_Modeling, Physics, Chemistry, Verification, Discrete_Math, Statistics
;
; Constraints:
;   1. Must take CS_Modeling OR Physics OR Chemistry
;   2. CS_Modeling => Discrete_Math
;   3. Verification => CS_Modeling
;   4. (Physics OR Chemistry) => Statistics
;   5. Statistics AND Discrete_Math are at the same time (can't take both)
;   6. CS_Modeling AND Physics are at the same time (can't take both)
;   7. Verification AND Chemistry are at the same time (can't take both)
;
; Questions:
;   Q1: Is it possible to take Verification AND all its preliminaries?
;   Q2: Is it possible to take Physics AND Discrete Math?
 
(push)
(declare-const CS_Modeling Bool)
(declare-const Physics Bool)
(declare-const Chemistry Bool)
(declare-const Verification Bool)
(declare-const Discrete_Math Bool)
(declare-const Statistics Bool)
 
; Constraint 1: must take CS_Modeling OR Physics OR Chemistry
(assert (or CS_Modeling Physics Chemistry))
 
; Constraint 2: CS_Modeling => Discrete_Math
(assert (=> CS_Modeling Discrete_Math))
 
; Constraint 3: Verification => CS_Modeling
(assert (=> Verification CS_Modeling))
 
; Constraint 4: Physics => Statistics, Chemistry => Statistics
(assert (=> Physics Statistics))
(assert (=> Chemistry Statistics))
 
; Constraint 5: NOT (Statistics AND Discrete_Math) at same time
(assert (not (and Statistics Discrete_Math)))
 
; Constraint 6: NOT (CS_Modeling AND Physics)
(assert (not (and CS_Modeling Physics)))
 
; Constraint 7: NOT (Verification AND Chemistry)
(assert (not (and Verification Chemistry)))
 
; Q1: Can we take Verification AND all its prerequisites?
; Verification needs CS_Modeling, CS_Modeling needs Discrete_Math
(push)
(assert Verification)
(assert CS_Modeling)
(assert Discrete_Math)
(check-sat)   ; Expected: unsat (Statistics and Discrete_Math conflict via CS_Modeling)
; Explanation: Verification => CS_Modeling => Discrete_Math,
; but must take one of {CS_Modeling, Physics, Chemistry} and CS_Modeling is fine,
; however Statistics and Discrete_Math can't coexist and no Physics/Chemistry needed
; Actually: CS_Modeling doesn't require Statistics! Let's check properly.
; With CS_Modeling=T, Discrete_Math=T, Verification=T, Physics=F, Chemistry=F,
; Statistics is unconstrained (F is fine). So this SHOULD be sat!
(pop)
 
; Re-check Q1 properly:
(push)
(assert Verification)
; Verification => CS_Modeling (from constraint 3, automatically handled)
; Check if consistent:
(check-sat)   ; Should be sat
(get-model)
(pop)
 
; Q2: Can we take Physics AND Discrete Math?
; Physics requires Statistics (constraint 4).
; Statistics AND Discrete_Math conflict (constraint 5).
; So: Physics => Statistics, Statistics => NOT Discrete_Math. Contradiction.
(push)
(assert Physics)
(assert Discrete_Math)
(check-sat)   ; Expected: unsat
(pop)
 
(pop)
 
 
; ============================================================
; EXERCISE 2: Wedding Seating
; ============================================================
; Three chairs: left(0), middle(1), right(2)
; Three people: Alice(A), Bob(B), Charlie(C)
; Each person sits in exactly one chair, each chair has exactly one person.
;
; Constraints:
;   1. Alice does NOT sit next to Charlie
;   2. Alice does NOT sit on the leftmost chair
;   3. Bob does NOT sit to the right of Charlie
;
; Variables: seat_A, seat_B, seat_C in {0,1,2} (left=0, middle=1, right=2)
 
(push)
(declare-const seat_A Int)
(declare-const seat_B Int)
(declare-const seat_C Int)
 
; Each person sits in a valid chair
(assert (and (<= 0 seat_A) (<= seat_A 2)))
(assert (and (<= 0 seat_B) (<= seat_B 2)))
(assert (and (<= 0 seat_C) (<= seat_C 2)))
 
; All seats are distinct (bijection)
(assert (distinct seat_A seat_B seat_C))
 
; Constraint 1: Alice NOT next to Charlie: |seat_A - seat_C| > 1
; i.e. NOT (|seat_A - seat_C| == 1)
; i.e. NOT (seat_A - seat_C == 1 OR seat_C - seat_A == 1)
(assert (not (or (= (- seat_A seat_C) 1) (= (- seat_C seat_A) 1))))
 
; Constraint 2: Alice NOT on leftmost chair (not seat 0)
(assert (not (= seat_A 0)))
 
; Constraint 3: Bob NOT to the right of Charlie: NOT (seat_B > seat_C)
(assert (not (> seat_B seat_C)))
 
(check-sat)
; Expected: unsat (Alice can't sit next to Charlie, Bob can't be to the right of Charlie, and Alice can't be on the leftmost chair)
; (get-model) is not needed since unsat, but if we change constraints to make it sat, we could get the model to see the seating arrangement.
(pop)
 