/* C23's [[_Noreturn]] is deprecated, but the one that <stdnoreturn.h> writes for [[noreturn]] (1.6.218; clang's warn_deprecated_noreturn_spelling) */
#include <stdlib.h>
[[_Noreturn]] void f(void);
[[noreturn]] void g(void) { exit(1); }
[[___Noreturn__]] void h(void);
[[deprecated, _Noreturn]] void i(void);
[[maybe_unused]] [[_Noreturn]] void j(void) { exit(1); }
#define NR [[_Noreturn]]
NR void k(void);
#include <stdnoreturn.h>
[[noreturn]] void l(void);
noreturn void m(void);
int main(void) { return 0; }
