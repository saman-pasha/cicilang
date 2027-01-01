extern "C" { void *memcpy(void *, const void *, unsigned long); void *memset(void *, int, unsigned long); int memcmp(const void *, const void *, unsigned long); }
struct R { int a, b; };
void f(const char *s, char *b, R *r, R *q) {
  memcpy(b, s, sizeof s);
  __builtin_memcpy(b, s, sizeof s);
  __builtin___memcpy_chk(b, s, sizeof s, __builtin_object_size(b, 0));
  __builtin_memset(r, 0, sizeof r);
  __builtin_memmove(r, q,
                    sizeof(R *));
  (void)__builtin_memcmp(r, q, sizeof q);
  __builtin___memset_chk(r, 0, sizeof(r), __builtin_object_size(r, 0));
  (void)__builtin_strncmp(s, b, sizeof(s));
  __builtin_bzero(r, sizeof r);
}
