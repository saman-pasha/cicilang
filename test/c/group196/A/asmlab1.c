/* an asm label's argument (clang's ParseSimpleAsm): an empty string, a wide and a Unicode one, what is no string and what stands after it */
#define PREFIX ""
int f1(void) __asm__(PREFIX "f1_");
int f2(void) __asm__("" UNDEFINED ".x");
int f3(void) __asm__("a" "b" f3);
int f4(void) __asm__(3);
int f5(void) __asm__();
int f6(void) __asm__(L"a");
int f7(void) __asm__(u8"a");
extern int x __asm__("");
int f8(void) __asm__("a";
int last(void) { return f1() + x + zz; }
