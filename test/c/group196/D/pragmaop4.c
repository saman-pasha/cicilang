#define S(x) #x
#define XS(x) S(x)
#define P(a, b) a##b
#define MSG(x) _Pragma(S(message(x)))
#define TODO(x) MSG("todo: " x)
#define LOC __FILE__ ":" XS(__LINE__)
char *a = S(b);
int P(q, r);
_Pragma("message(\"one\")")
int l = __LINE__ + __COUNTER__;
#if __LINE__ > 3 && P(1, 2) == 12
_Pragma("message(\"two\")")
#endif
char *d = __DATE__, *t = __TIME__;
MSG("three")
TODO("four")
MSG(XS(__LINE__))
int f(void) { _Pragma("GCC warning \"five\"") return 0; }
_Pragma("message \"six\" \"seven\"")
_Pragma("pack(push, 1)") struct Q { char c; int i; }; _Pragma("pack(pop)")
_Pragma("GCC diagnostic push")
_Pragma("message(\"eight\")") int g;
int main(void) { return sizeof(struct Q) == 5 ? 0 : 1; }
