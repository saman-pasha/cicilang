/* ... and a Darwin target's section, which Mach-O refuses, by such a macro */
#define S section("s")
__attribute__((S)) int k;
char c = 300;
