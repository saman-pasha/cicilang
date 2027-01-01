/* the code that a CPU feature flag gives (1.6.164; the driver gate): x86-64's popcnt by -mpopcnt and not by -mno-popcnt, and
   aarch64's LSE atomics by +lse, where clang's object has them; and aarch64's half-precision product by +fp16, not by
   +fp16+nofp16, whose object converts to single precision as clang's */
int pop(unsigned x) { return __builtin_popcount(x); }
int c;
int bump(void) { return __atomic_fetch_add(&c, 1, __ATOMIC_SEQ_CST); }
_Float16 hmul(_Float16 a, _Float16 b) { return a * b; }
