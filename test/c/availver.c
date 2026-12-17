/* an availability attribute's version of three numbers, of underscores and from a macro's argument, as Apple's headers write them (1.6.163) */
void f(void) __attribute__((availability(macos,introduced=10.15.4)));
void g(void) __attribute__((availability(macosx,introduced=10.4,deprecated=10.15.2,message="x")));
void h(void) __attribute__((availability(macos,introduced=10_15_4)));
#define AV(v) __attribute__((availability(macos,introduced=v,obsoleted=12.0.1)))
void k(void) AV(11.0.1);
struct S { int deprecated; };
int main(void) { struct S s; s.deprecated = 1; f(); return s.deprecated - 1; }
void f(void) {}
