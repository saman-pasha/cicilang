/* layouts of vectors past sixteen bytes by the machine: aarch64 and a Mac align them at sixteen (1.6.196) */
typedef int V8 __attribute__((vector_size(32))); typedef int V16 __attribute__((vector_size(64))); struct S { int a; V8 v; }; struct T { char c; V16 v; int z; };
#if defined __aarch64__ || defined __APPLE__ && !defined __AVX__
_Static_assert(sizeof(struct S) == 48 && _Alignof(V8) == 16 && _Alignof(V16) == 16 && sizeof(struct T) == 96 && __builtin_offsetof(struct T, z) == 80, "sixteen");
#elif defined __APPLE__
_Static_assert(sizeof(struct S) == 64 && _Alignof(V8) == 32 && _Alignof(V16) == 32 && sizeof(struct T) == 128, "thirty-two");
#else
_Static_assert(sizeof(struct S) == 64 && _Alignof(V8) == 32 && _Alignof(V16) == 64 && sizeof(struct T) == 192, "their size");
#endif
int f(struct S *p, V8 *q) { p->v = *q; return p->v[1]; }
