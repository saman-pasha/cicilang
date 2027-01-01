// 1.6.214: a floating literal for an enumeration has no word of its value
enum Q { a }; typedef enum { b0 } B; struct S { enum Q m; }; enum Q g = 1.5; void t(enum Q); enum Q r(void) { return 1.5; }
int f(double d) { enum Q e = 1.5; B b = 1.5; e = 2.5; b = 2.5f; struct S s = { 1.5 }; e = 1e40; e += 1.5; unsigned u = 1.5; t(2.5); e = d; e = 3.5L; e = -1.5; return e; }
