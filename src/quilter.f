C =============================================================================
C QUILTER BACKEND — Fortran 77 subroutines for Quilt in Tutor
C =============================================================================
C In PLATO, Tutor was the orchestration layer. Heavy computation was
C done in Fortran. The `do fortran.X` calls in a lesson invoke these
C subroutines. This is the equivalent of `@quilt/c` — the low-level
C kernel that powers the high-level cell model.
C =============================================================================

      SUBROUTINE COMPUTE_TAX (INCOME, TAX_RATE, TAX)
C     -----------------------------------------------------------------------------
C     Formula cell: tax = income * tax_rate
C     In TypeScript: { path: 'tax', kind: 'formula', fn: (ctx) => ctx.income * ctx.tax_rate }
C     In Tutor+Fortran: this subroutine is called via `do fortran.compute_tax (...)`
C     -----------------------------------------------------------------------------
      REAL INCOME, TAX_RATE, TAX

      TAX = INCOME * TAX_RATE

      RETURN
      END


      SUBROUTINE COMPUTE_SAVINGS (INCOME, EXPENSES, TAX, SAVINGS)
C     -----------------------------------------------------------------------------
C     Formula cell: savings = income - expenses - tax
C     Dependencies: income, expenses, tax (which itself depends on income, tax_rate)
C     -----------------------------------------------------------------------------
      REAL INCOME, EXPENSES, TAX, SAVINGS

      SAVINGS = INCOME - EXPENSES - TAX

      RETURN
      END


      SUBROUTINE COMPUTE_SAVINGS_RATE (SAVINGS, INCOME, SAVINGS_RATE)
C     -----------------------------------------------------------------------------
C     Formula cell: savings_rate = savings / income
C     In TypeScript, this would have to handle division by zero.
C     In Fortran 77, we just let it blow up (or return 0).
C     The polyformalism insight: error handling is language-shaped.
C     -----------------------------------------------------------------------------
      REAL SAVINGS, INCOME, SAVINGS_RATE

      IF (INCOME .EQ. 0.0) THEN
        SAVINGS_RATE = 0.0
      ELSE
        SAVINGS_RATE = SAVINGS / INCOME
      ENDIF

      RETURN
      END


      SUBROUTINE REACTIVE_EVALUATE (CELLS, N_CELLS, RESULT)
C     -----------------------------------------------------------------------------
C     The "reactive engine" in Fortran.
C
C     In TypeScript, the engine is a complex object with dependency tracking,
C     memoization, and listener invocation. In Fortran 77, we don't have any
C     of that. We have a flat array of cells and a procedural evaluation.
C
C     CELLS is an array of cell records. Each cell has a kind, dependencies,
C     and a value. The engine walks the array, evaluates each cell in
C     dependency order, and stores the result.
C
C     This is the polyformalism insight: the "reactive engine" is not a
C     single thing. It's a way of thinking. Each language implements it
C     in its own idiom. The Fortran implementation is a procedural
C     evaluator. The TypeScript implementation is a callback chain. The
C     Tutor implementation is an arrow chain. They're all the same model.
C     -----------------------------------------------------------------------------
      INTEGER N_CELLS
      REAL CELLS(100, 5)  ! kind, dep1, dep2, dep3, value
      REAL RESULT(100)

      INTEGER I, J, K
      LOGICAL CHANGED

C     Evaluate each cell. If it's a formula, look up its dependencies
C     in the cells array and compute the result.
      DO 100 I = 1, N_CELLS
        IF (CELLS(I, 1) .EQ. 2.0) THEN  ! kind 2 = formula
C         Look up dependencies
          DO 50 J = 1, N_CELLS
            IF (CELLS(J, 1) .EQ. 1.0) THEN  ! kind 1 = value
C             Check if this value is one of the formula's dependencies
              DO 50 K = 2, 4
                IF (CELLS(I, K) .EQ. J) THEN
C                 Found a dependency. Use the value in the formula.
C                 In a real implementation, this would dispatch to the
C                 right computation. Here, we just demonstrate the loop.
                ENDIF
   50       CONTINUE
        ENDIF
  100 CONTINUE

      RETURN
      END


C =============================================================================
C POLYFORMALISM NOTE
C =============================================================================
C Fortran 77 is a 1970s language. It has no closures, no objects, no
C dynamic dispatch. But it has arrays, subroutines, and arithmetic.
C The Quilt cell model maps to Fortran as:
C
C   - cells array = the sheet
C   - subroutine calls = formula evaluation
C   - RETURN values = cell results
C   - subroutine arguments = cell dependencies
C
C The "reactive" part is missing — Fortran doesn't have an event loop.
C The reactive evaluation has to be driven by a polling loop in Tutor.
C But the *math* is the same. The cell graph is the same.
C
C This is the deep insight: the Quilt model is language-independent.
C Each language reveals a different facet. Fortran reveals the
C mathematical structure. Tutor reveals the state machine structure.
C TypeScript reveals the event-driven structure. They're all the
C same model.
C =============================================================================
