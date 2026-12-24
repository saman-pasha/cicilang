int a __attribute__((cmse_nonsecure_call));
int f(int) __attribute__((cmse_nonsecure_call));
struct __attribute__((cmse_nonsecure_call)) S { int a; };
int b __attribute__((riscv_vls_cc(128)));
int g(int) __attribute__((riscv_vls_cc(128)));
int h(int) __attribute__((riscv_vls_cc));
int c __attribute__((cmse_nonsecure_entry));
int k(int) __attribute__((cmse_nonsecure_entry));
typedef int (*P)(int) __attribute__((cmse_nonsecure_call));
