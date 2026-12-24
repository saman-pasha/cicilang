_Static_assert(__builtin_strlen("abc") == 3, "");
int a[__builtin_strlen("abcd")];
_Static_assert(sizeof a == 16, "");
int g = __builtin_strlen("xy");
enum { K = __builtin_strlen("xyz") };
_Static_assert(__builtin_strcmp("a", "a") == 0, "");
_Static_assert(__builtin_memcmp("ab", "ab", 2) == 0, "");
int f(int x) { switch (x) { case __builtin_strlen("ab"): return 1; } return K; }
