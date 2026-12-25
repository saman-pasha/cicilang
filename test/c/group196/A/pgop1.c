/* _Pragma is the #pragma of its text (C17 6.10.9), in a macro's argument too: a cap, a macro kept, a message with its places */
int printf(const char *, ...);
#define ID(x) x
#define TWO(x) x x
#define NONE(x)
#define S(x) #x
#define DO(x) _Pragma(#x)
#define WRAP(x) ID(x)
#define IN(x) _Pragma("GCC warning \"seven\"") x
_Pragma("GCC warning \"zero\"")
ID(_Pragma("GCC warning \"hey\"") int a;)
ID(_Pragma("pack(1)") struct s { char a; int b; }; _Pragma("pack()"))
struct t { char a; int b; };
TWO(_Pragma("GCC warning \"two\""))
const char *p = S(_Pragma("GCC warning \"three\""));
NONE(_Pragma("GCC warning \"four\""))
ID(DO(GCC warning "five") int b;)
WRAP(_Pragma("GCC warning \"six\""))
ID(IN(int d;))
#define X 1
_Pragma("push_macro(\"X\")")
#undef X
#define X 2
int x2 = X;
DO(pop_macro("X"))
int x1 = X;
DO(options align=packed) struct u { char a; double b; }; DO(options align=reset)
DO(redefine_extname say puts)
int say(const char *);
static int one(void) { int i, k = 0; DO(unroll) for (i = 0; i < 3; i++) k += i; return k; }
int main(void) {
  int i, k = 0;
  DO(clang loop unroll(enable)) for (i = 0; i < 3; i++) k += i;
  ID(DO(unroll) for (i = 0; i < 3; i++) k += i;)
  k += one();
  printf("%zu %zu %zu %s %d %d %d\n", sizeof(struct s), sizeof(struct t), sizeof(struct u), p, x2, x1, k);
  say("puts");
  return 0;
}
