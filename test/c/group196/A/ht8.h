static int p1(void) { return 2 ^ 8; }
int q1 __attribute__((bogus5));
static int p2(void) { return 10 ^ 5; } int q2 __attribute__((bogus6));
#warning in
static int p3(void) { return 2 ^ 16; } signed char big = 300;
static int p4(void) { signed char s = 301; return s + (2 ^ 9); }
