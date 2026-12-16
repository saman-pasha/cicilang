/* fmod on Apple's arm64 is LLVM's frem of its two operands in their order (1.6.159) */
double fmod(double, double);
double g(void) { return fmod(7.5, 2.0); }
