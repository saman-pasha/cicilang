/* A LIST THAT NAMES A MACRO, IN A FILE WHOSE MACROS WRITE NO ATTRIBUTE, for the driver gate (1.6.167): the list alone is put
   in place -- a macro's name that is an unknown attribute's is said with its note, one that is `unused' says none */
#define NAME unsed
#define GOOD unused
#define FMT format(printf, 1, 2)
__attribute__((NAME)) static int m5;
__attribute__((GOOD)) static int m6;
__attribute__((FMT, noretrun)) void m7(const char *, ...);
[[gnu::NAME]] static int m8;
int main(void) { return m5 + m6 + m8; }
