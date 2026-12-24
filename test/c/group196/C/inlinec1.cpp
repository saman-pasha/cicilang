/* AN INLINE FUNCTION IS ONE DEFINITION IN THE PROGRAM (1.6.196; [dcl.inline]/6): of C linkage, and defined after an inline
   declaration of it: each symbol's kind in this program by nm, W a weak definition, which two units of one header may both hold */
#include <cstdio>
#include <unistd.h>
extern "C" { inline int k_g1(int a) { return a; } inline int k_g2(int a); int k_g2(int a) { return a; } int k_g3(int a) { return a; } }
extern "C" inline int k_g4(int a) { return a; }
inline int k_h1(int); int k_h1(int a) { return a; } int k_h1(long a) { return (int)a + 1; }
namespace n { inline int k_a(int); int k_a(int a) { return a; } int k_b(int); }
inline int n::k_b(int a) { return a + 1; }
int main() {
  printf("%d %d\n", k_g1(1) + k_g2(2) + k_g3(3) + k_g4(4), k_h1(5) + k_h1(6L) + n::k_a(7) + n::k_b(8)); fflush(stdout);
  char c[200]; snprintf(c, sizeof c, "nm /proc/%d/exe | awk '$3 ~ /k_/ { print $2, $3 }' | LC_ALL=C sort", (int)getpid());
  FILE *p = popen(c, "r"); if (!p) return 1;
  char l[200]; while (fgets(l, sizeof l, p)) fputs(l, stdout);
  return pclose(p) != 0;
}
