/* machosec4.c: a section in an attribute that a macro's body holds, and no section that names a macro, Mach-O's fault on a
   Darwin target with clang's note of the macro, for the driver gate (1.6.174) */
#define SEC __attribute__((section("bad")))
int q1 SEC = 1;
int h(void) { return q1; }
