// C++20'S STEP OF A VOLATILE OBJECT (1.6.182; clang's -Wdeprecated-volatile): an increment and a decrement, prefix and postfix, of a
// volatile object, a global and through a pointer, are deprecated at C++20; a compound assignment and a plain one say nothing, and
// below C++20 nothing is said
volatile int g;
void d3() { g++; ++g; g--; --g; g += 2; g |= 1; g = 3; }
void d4(volatile int *p) { (*p)++; *p += 1; }
struct S { volatile long n; };
void d5(S &s) { s.n++; }
