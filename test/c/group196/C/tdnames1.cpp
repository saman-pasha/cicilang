// 1.6.214: a struct, a union and an enumeration of no name are the typedef that names them, and a tag and its typedef are one type as a template argument
extern "C" int printf(const char *, ...);
template <class Q> Q z() { return Q{}; } template <class Q> struct M { Q q{}; static int n; M() { ++n; } }; template <class Q> int M<Q>::n = 0;
typedef struct Pl { int v; } PlT; typedef enum Co { r, g } CoT; typedef union Un { int a; float b; } UnT; typedef struct { int w; } An; using An2 = An; typedef PlT PlT2; typedef PlT *PlP; typedef struct Fw FwT; struct Fw { int k; };
template <class A, class B> constexpr bool same = false; template <class A> constexpr bool same<A, A> = true;
int main() { M<PlT> a; M<Pl> b = a; M<PlT2> c = b; M<CoT> d; M<Co> e = d; M<UnT> f; M<Un> g2 = f; M<An> h; M<An2> i = h; M<PlP> j; M<Pl *> k = j; M<FwT> l; M<Fw> m = l;
  printf("%d %d %d %d %d %d\n", &z<PlT> == &z<Pl>, &z<PlT2> == &z<Pl>, &z<CoT> == &z<Co>, &z<UnT> == &z<Un>, &z<An2> == &z<An>, &z<FwT> == &z<Fw>);
  printf("%d %d %d %d %d %d %d\n", M<Pl>::n, M<CoT>::n, M<Un>::n, M<An>::n, M<PlT *>::n, M<Fw>::n, same<M<PlT>, M<Pl>> + same<M<CoT>, M<Co>> + same<M<FwT>, M<Fw>> + same<M<UnT>, M<Un>>); (void) c; (void) e; (void) g2; (void) i; (void) k; (void) m; }
