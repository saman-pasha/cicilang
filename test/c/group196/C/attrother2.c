int a1 __attribute__((swift_newtype(struct)));
int a2(int) __attribute__((swift_wrapper(enum)));
struct __attribute__((swift_newtype(struct))) S { int a __attribute__((swift_newtype(enum))); int b : 3 __attribute__((swift_newtype(enum))); };
enum __attribute__((swift_newtype(struct))) E { X __attribute__((swift_newtype(struct))) };
typedef int T __attribute__((swift_newtype(struct)));
typedef int T2 __attribute__((swift_newtype(bogus)));
int c3(int) __attribute__((swift_error(bogus)));
int c4 __attribute__((swift_error(none)));
void f(int p __attribute__((swift_newtype(struct)))) { int l __attribute__((swift_newtype(struct))); static int s __attribute__((swift_newtype(struct))); q: __attribute__((swift_newtype(struct))); goto q; }
int zx __attribute__((swift_name("a")));
int zf(int) __attribute__((swift_name("f(_:)")));
int g(int) __attribute__((swift_private));
int h(int) __attribute__((swiftcall));
int k(int) __attribute__((swift_error(none)));
struct __attribute__((swift_newtype(struct))) SZ { int a; };
int m __attribute__((swift_attr("a")));
