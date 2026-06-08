# Viper Complete Cheat Sheet
*Compiled from crash course — MSP exam prep*

---

## 1. Core Syntax at a Glance

```viper
method name(param: Type) returns (ret: Type)
  requires <precondition>        // what must be true BEFORE call
  ensures  <postcondition>       // what must be true AFTER call
  decreases <measure>            // termination proof
{
  var x: Int                     // declare (arbitrary initial value!)
  var x: Int := 5                // declare + assign
  x := 5                         // assign (NOT =, always :=)
  
  if (cond) { ... } else { ... }
  
  while (cond)
    invariant <inv>
    decreases <measure>
  { ... }
  
  assert <fact>                  // Viper MUST prove this
  assume <fact>                  // Viper accepts this as true (no proof)
}

function name(param: Type): RetType
  requires <precondition>
  ensures  result == <something> // 'result' = return value of function
{ <pure expression> }            // no statements, no variables, no side effects
```

---

## 2. Types

| Type | Notes |
|------|-------|
| `Int` | Arbitrary precision — no overflow |
| `Bool` | Boolean |
| `Seq[Int]` | Immutable sequence of integers |
| `Seq[Bool]` | Immutable sequence of booleans |

### Sequence operations
```viper
|s|          // length
s[i]         // element at index i (0-based)
s[0..3]      // slice: elements at 0, 1, 2 (excludes 3)
```

---

## 3. Logical Operators

| Operator | Meaning | Notes |
|----------|---------|-------|
| `&&` | AND | |
| `\|\|` | OR | |
| `!` | NOT | |
| `==>` | implication | `A ==> B` means "if A then B" |
| `<==>` | iff | |
| `==` | equality | **NOT `=`** — `=` is assignment only |
| `!=` | inequality | |

### Quantifiers (specs only, not in code)
```viper
// For all
forall i: Int :: 0 <= i && i < |s| ==> s[i] > 0

// There exists
exists i: Int :: 0 <= i && i < |s| && s[i] == 0
```

> **`forall` returns Bool, NOT Int. You cannot use it to count.**
> Counting always needs a recursive function.

---

## 4. assert vs assume

```viper
assert x >= 0    // Viper must PROVE this — fails verification if it can't
assume x >= 0    // Viper accepts this as true — used to model unknown inputs
```

---

## 5. Methods vs Functions

| | `method` | `function` |
|--|----------|------------|
| Has side effects | yes | no |
| Can have loops/variables | yes | no |
| Used in specs | no | yes |
| Recursive | yes (with decreases) | yes (with decreases) |
| Body | statements | single pure expression |

---

## 6. Forward Reasoning (Strongest Postcondition)

**Given**: `requires` (precondition)  
**Find**: `ensures` (strongest postcondition)  
**Direction**: read code top to bottom, propagate what you know

### Rules:
- After `r := expr` → add `r == expr` to what you know
- After `if (b)` true branch → add `b` to what you know
- After `if (b)` false branch → add `!b` to what you know
- Final postcondition joins both branches with `||` (or `==>` per branch)

### Example:
```viper
// { x > 0 && y >= x }
var a: Int := x + 1
// { a == x + 1 && a > 1 && y >= x }
var b: Int := a * 2
// { b == a * 2 && b == 2*x+2 && b > 2 && y >= x }
if (b > y) {
  // { b > y && b == 2*x+2 }
  r := b - y
  // { r == b - y && r > 0 }
} else {
  // { b <= y && b == 2*x+2 }
  r := y - b
  // { r == y - b && r >= 0 }
}
// { (b > y ==> r == b - y) && (b <= y ==> r == y - b) }
ensures (b > y ==> r == b - y) && (b <= y ==> r == y - b)
```

> **Key rule**: for a simple assignment `r := expr`, strongest postcondition is always `r == expr`. Never just `r >= something` — you lose the relationship.

---

## 7. Backward Reasoning (Weakest Precondition)

**Given**: `ensures` (postcondition)  
**Find**: `requires` (weakest precondition)  
**Direction**: read code bottom to top, substitute backwards

### Rules:
- To find WP of `r := expr` w.r.t. postcondition Q: **substitute `r` with `expr` in Q**
- For `if/else`: WP = `(cond ==> WP_then) && (!cond ==> WP_else)`

### Example:
```viper
// { r > 10 }  ← start here, given postcondition
r := z - 3
// substitute r with z-3: { z - 3 > 10 } = { z > 13 }
var z: Int := r + y
// substitute z with r+y: { r + y > 13 }
r := x * 2
// substitute r with x*2: { x*2 + y > 13 }
requires x * 2 + y > 13    // ← this is the WP
```

> **Show all intermediate steps as comments** — partial credit is awarded per step on the exam.

---

## 8. Loop Invariants — The Main Boss

### What Viper checks:
1. **Init**: Is the invariant true *before* the loop starts?
2. **Maintenance**: If invariant holds at start of iteration (and condition is true), does it hold after the body?
3. **Usefulness**: Does `invariant && !condition` imply the postcondition?

### The three-question method to find invariants:
1. What are the **bounds** on my loop variable?
2. What **relationship** holds between variables mid-loop? (partial progress)
3. What do I need **after** the loop? (work backwards from the assert/postcondition)

### Golden rule on bounds:
```viper
// Loop condition uses <
while (i < |s|) ...

// Invariant uses <= (must hold when loop exits at i == |s|)
invariant 0 <= i && i <= |s|   // ALWAYS <=, never <
```

### Worked template:
```viper
// Loop that builds result over sequence
var i: Int := 0
while (i < |s|)
  invariant 0 <= i && i <= |s|          // bounds — always needed
  invariant result == f(s, i)           // partial progress — matches helper function
  decreases |s| - i                     // termination
{
  // update result using s[i]
  i := i + 1
}
// After loop: i == |s|, so result == f(s, |s|) ✓
```

---

## 9. Termination (decreases)

Add to both loops and recursive functions. The expression must:
- **Strictly decrease** each iteration/call
- Be **bounded below** (usually by 0)

```viper
// Loop counting up to n
decreases n - i

// Loop counting down
decreases r

// Iterating a sequence
decreases |s| - i

// Euclid / two-variable
decreases a + b

// Recursive function on sequence
decreases |s| - i    // or just: decreases exp (for power function)
```

---

## 10. Recursive Helper Functions — The Counting Pattern

**Critical**: `forall` is Bool only. To COUNT things, always use a recursive function.

### Template:
```viper
function count_something(s: Seq[Int], i: Int): Int
  requires 0 <= i && i <= |s|
{
  i == 0 ? 0 : (s[i-1] satisfies condition ? 1 : 0) + count_something(s, i-1)
}
```

### Real examples:

```viper
// Count occurrences of target in s[0..i)
function count_occ(s: Seq[Int], target: Int, i: Int): Int
  requires 0 <= i && i <= |s|
{
  i == 0 ? 0 : (s[i-1] == target ? 1 : 0) + count_occ(s, target, i-1)
}

// Count positives in s[0..i)
function count_pos(s: Seq[Int], i: Int): Int
  requires 0 <= i && i <= |s|
{
  i == 0 ? 0 : (s[i-1] > 0 ? 1 : 0) + count_pos(s, i-1)
}

// Check all positive in s[0..i)
function all_positive(s: Seq[Int], i: Int): Bool
  requires 0 <= i && i <= |s|
{
  i == 0 ? true : (s[i-1] > 0 && all_positive(s, i-1))
}

// Contains target in s[0..i)
function contains(s: Seq[Int], target: Int, i: Int): Bool
  requires 0 <= i && i <= |s|
{
  i == 0 ? false : (s[i-1] == target || contains(s, target, i-1))
}

// First occurrence index in s[0..i), or -1 if not found
function first_occurrence(s: Seq[Int], target: Int, i: Int): Int
  requires 0 <= i && i <= |s|
{
  i == 0 ? -1
         : (s[i-1] == target && first_occurrence(s, target, i-1) == -1
            ? i-1
            : first_occurrence(s, target, i-1))
}

// Max of s[0..i)
function max_so_far(s: Seq[Int], i: Int): Int
  requires 0 < i && i <= |s|
{
  i == 1 ? s[0] : (s[i-1] > max_so_far(s, i-1) ? s[i-1] : max_so_far(s, i-1))
}

// Sum of s[i..|s|)  — note: goes forward from i
function sum_rec(s: Seq[Int], i: Int): Int
  requires 0 <= i && i <= |s|
  decreases |s| - i
{
  i == |s| ? 0 : s[i] + sum_rec(s, i+1)
}

// Power: base^exp
function pow(base: Int, exp: Int): Int
  requires exp >= 0
  decreases exp
{
  exp == 0 ? 1 : base * pow(base, exp-1)
}

// GCD (Euclidean)
function gcd(x: Int, y: Int): Int
  requires x > 0 && y > 0
{
  x == y ? x : (x > y ? gcd(x - y, y) : gcd(x, y - x))
}
```

> **Key insight**: the helper function invariant and the postcondition always mirror each other.
> Invariant says `result == f(s, i)`, postcondition says `result == f(s, |s|)`.
> They shape each other — if you know one, you know the other.

---

## 11. Complete Method Patterns

### Pattern: iterate sequence, build result
```viper
function f(s: Seq[Int], i: Int): SomeType
  requires 0 <= i && i <= |s|
{ ... }

method do_thing(s: Seq[Int]) returns (r: SomeType)
  requires |s| >= 0
  ensures r == f(s, |s|)
{
  r := <base case>
  var i: Int := 0
  while (i < |s|)
    invariant 0 <= i && i <= |s|
    invariant r == f(s, i)
    decreases |s| - i
  {
    // update r using s[i]
    i := i + 1
  }
}
```

### Pattern: sum with residual invariant
```viper
// When function counts from i onwards (not up to i):
invariant r + sum_rec(s, i) == sum_rec(s, 0)
// Because: r holds what's been summed, sum_rec(s,i) holds what's left
// At exit: r + 0 == sum_rec(s,0) ✓
```

### Pattern: search (find first)
```viper
method find_first(s: Seq[Int], target: Int) returns (idx: Int)
  requires |s| > 0
  requires exists i: Int :: 0 <= i && i < |s| && s[i] == target
  ensures 0 <= idx && idx < |s|
  ensures s[idx] == target
{
  idx := 0
  while (s[idx] != target)
    invariant 0 <= idx && idx < |s|   // idx < |s| OK here: precondition guarantees target exists
    invariant exists i: Int :: idx <= i && i < |s| && s[i] == target
    decreases |s| - idx
  {
    idx := idx + 1
  }
}
```

> Note: `idx < |s|` in the invariant is acceptable here (not `<=`) because
> the precondition guarantees we'll find the target before falling off the end.

### Pattern: Euclid GCD
```viper
method euclid(n: Int, m: Int) returns (res: Int)
  requires n > 0 && m > 0
  ensures res == gcd(n, m)
{
  var a: Int := n
  var b: Int := m
  while (a != b)
    invariant a > 0 && b > 0
    invariant gcd(a, b) == gcd(n, m)   // gcd is preserved — key invariant
    decreases a + b
  {
    if (a > b) { a := a - b }
    else       { b := b - a }
  }
  res := a
}
```

### Pattern: integer division
```viper
method divide(n: Int, d: Int) returns (q: Int, r: Int)
  requires n >= 0 && d > 0
  ensures r >= 0 && r < d
  ensures n == q * d + r
{
  q := 0
  r := n
  while (r >= d)
    invariant r >= 0
    invariant n == d * q + r   // division equation maintained throughout
    decreases r
  {
    r := r - d
    q := q + 1
  }
}
```

---

## 12. Function Preconditions — Keep Them Minimal

```viper
// WRONG — too strong, prevents using function when target doesn't exist
function first_occurrence(...): Int
  requires exists i: Int :: ...s[i] == target   // ❌

// RIGHT — function returns -1 when not found, no need to require existence
function first_occurrence(...): Int
  requires 0 <= i && i <= |s|    // ✅ just the index bounds
```

> If a function handles the "not found" case by returning a sentinel (-1, false, etc.),
> its precondition should NOT require the element exists.

---

## 13. Implication in Postconditions

Use `==>` for conditional guarantees:

```viper
ensures cnt > 0 ==> 0 <= first && first < |s|    // if found, index is valid
ensures cnt > 0 ==> s[first] == target            // if found, it's the target
ensures cnt == 0 ==> first == -1                  // if not found, sentinel

// Cleaner when result is a Bool:
ensures found == contains(s, target, |s|)         // exact equality, covers both cases
```

---

## 14. The is_valid_division Trap

Don't define validity using the operations you're trying to verify:

```viper
// WRONG — circular, uses / and % to define division
function is_valid_division(n: Int, d: Int, q: Int, r: Int): Bool {
  q == n/d && r == n % d   // ❌
}

// RIGHT — mathematical definition, no division operators
function is_valid_division(n: Int, d: Int, q: Int, r: Int): Bool {
  r >= 0 && r < d && n == q * d + r   // ✅
}
```

---

## 15. The == vs = Checklist

Every time you write a spec, scan for these:

| Context | Correct | Wrong |
|---------|---------|-------|
| Equality check in spec | `r == x + 1` | `r = x + 1` |
| Assignment in body | `r := x + 1` | `r == x + 1` |
| Equality in invariant | `invariant r == f(s, i)` | `invariant r = f(s, i)` |
| Equality in ensures | `ensures r == 0` | `ensures r = 0` |

---

## 16. Exam Format (per Exam Model)

**Subject 1**: Strongest postcondition — annotate every intermediate state as a comment  
**Subject 2**: Weakest precondition — annotate every intermediate state as a comment, working backwards  
**Subject 3**: Complex Viper problem (similar to Seminar 4) — functions, loops, invariants  
**Subject 4**: Complex Viper problem (similar to Seminar 5-6) — sequences, helper functions, termination

Open book: Viper tool, documentation, lecture notes, seminar work allowed.

### Annotation format for Subjects 1 & 2:
```viper
// { x > 0 && y >= x }    ← precondition
var a: Int := x + 1
// { a == x + 1 && a > 1 && y >= x }   ← intermediate, between EVERY statement
var b: Int := a * 2
// { b == a * 2 && ... }
```
Partial credit is given per correct intermediate step — always show your work.

---

## 17. Common Mistakes Checklist

Before submitting any answer, check:

- [ ] `==` not `=` in all specs and invariants
- [ ] Loop invariant bound uses `<=` not `<` (so it holds at loop exit)
- [ ] Helper function invariant mirrors postcondition exactly (`==` not `>=`)
- [ ] Recursive function has `decreases`
- [ ] Function preconditions are minimal (don't require existence unless truly needed)
- [ ] `forall` used for Bool properties only, recursive function used for counting
- [ ] Strongest postcondition includes `r == expr`, not just `r >= something`
- [ ] Weakest precondition is exactly what's needed, not overly restrictive

---

## 18. Quick Reference — What to Write When

| Exam asks for | Write |
|--------------|-------|
| Strongest postcondition | `r == <exact expression>` relating output to input |
| Weakest precondition | Substitute backwards through each statement |
| Loop invariant | bounds `&&` partial progress using helper function |
| Termination of loop | `decreases <expr that shrinks>` |
| Termination of recursion | `decreases <param that shrinks>` on the function |
| Helper function body | Ternary base case + recursive case |
| Helper function precondition | Just index bounds: `0 <= i && i <= |s|` |
