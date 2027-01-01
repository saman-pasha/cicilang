/* machosec3.c: sections that a string's macro writes, and no macro that holds an attribute, each Mach-O's fault on a Darwin
   target with clang's note of each macro, for the driver gate (1.6.174): the file's own tokens name the macro */
#define SECM "bad"
#define SECN SECM
int q4 __attribute__((section(SECM))) = 4;
int q5 __attribute__((section(SECN))) = 5;
int g(void) { return q4 + q5; }
