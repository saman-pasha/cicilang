// the words of a class template instance name its arguments by their namespaces (1.6.214)
namespace n { struct A {}; template <class T> struct V { T t; };  }
struct C {}; template <class T> struct W { T t; };
int main() { n::V<n::A> v; int x = v; n::V<C> w; x = w; W<n::A> u; x = u; W<n::V<n::A>> q; x = q; }
