typedef int OldT __attribute__((deprecated));
struct __attribute__((deprecated)) Old { int a; };
struct M { int o __attribute__((deprecated)); int n; };
OldT proto(OldT x);
typedef OldT Again;
struct Rec { OldT m; struct Old *p; };
extern OldT ext;
int sz(int a[sizeof(((struct M *)0)->o)]);
void f(void) __attribute__((warn_unused_result));
__attribute__((warn_unused_result)) void g(int);
[[nodiscard]] void k(void);
int ok(void) __attribute__((warn_unused_result));
__attribute__((pure)) void hp(void);
static inline int inl(OldT a) { return a; }
enum EE { EA = sizeof(OldT) };
int hb[(1, 2)];
