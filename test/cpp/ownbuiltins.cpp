// builtins' names of C++ linkage, a namespace's, a class's and a static function's, beside those of C linkage, each called and
// thrown away: the library function's attribute only for a name of C linkage that no definition of the unit owns (1.6.173)
inline int toupper(int c) { return c; }
int isdigit(int c);
extern "C" int tolower(int);
extern "C" { inline int isalpha(int c) { return c; } }
namespace n { int isupper(int c); extern "C" int islower(int c); }
static int isspace(int c) { return c; }
extern "C" { static int isprint(int c) { return c; } }
struct S { static int ispunct(int c) { return c; } };
void f(int i) {
  toupper(i);
  isdigit(i);
  tolower(i);
  isalpha(i);
  n::isupper(i);
  n::islower(i);
  isspace(i);
  isprint(i);
  S::ispunct(i);
}
