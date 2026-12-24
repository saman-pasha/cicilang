// clang++'s symbol and signature of pass_object_size, called by an asm label with the size given
extern "C" int printf(const char *, ...);
int sz(void *const p __attribute__((pass_object_size(1))), int k) { return (int)__builtin_object_size(p, 1) + k; }
namespace n { int dy(const char *const p __attribute__((pass_dynamic_object_size(0)))) { return (int)__builtin_dynamic_object_size(p, 0); } }
int asz(void *, unsigned long, int) __asm__("_Z2szPvU17pass_object_size1i");
int ady(const char *, unsigned long) __asm__("_ZN1n2dyEPKcU25pass_dynamic_object_size0");
int main() { char b[6]; printf("%d %d %d %d\n", sz(b, 1), asz(b, 40, 2), n::dy(b), ady(b, 9)); }
