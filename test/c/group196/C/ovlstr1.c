/* cicilang 1.6.214: a string literal's own type in an overload's note */
__attribute__((overloadable)) int ov(int); __attribute__((overloadable)) int ov(double); int k2(void) { return ov("a"); }
