// two instances of one C++ type that the desugaring holds apart, over a typedef of an enumeration (1.6.148): a function
// template's, `green<Color>' and `green<ColorT>', and a class template's, `B<Color>' and `B<ColorT>', with a constructor,
// a destructor, a member and a static data member; one symbol keeps one name, the other the desugaring's, where LLVM said
// `invalid redefinition of function '_Z5greenI5ColorEiv''
#include <cstdio>
enum Color { Red, Green };
typedef Color ColorT;
template <class E> int green() { return (int)E::Green; }
template <class T> struct B { static int n; int f() { return (int)T::Green + 5; } B() {} ~B() {} };
template <class T> int B<T>::n = 7;
int main() { B<Color> x; B<ColorT> y; std::printf("%d %d %d %d %d %d\n", green<Color>(), green<ColorT>(), x.f(), y.f(), B<Color>::n, B<ColorT>::n); return 0; }
