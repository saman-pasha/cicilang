extern "C" int printf(const char *, ...);
template <int... I> struct Seq {}; template <int I, class T> struct Leaf { T v; }; template <class S, class... T> struct TupB; template <int... I, class... T> struct TupB<Seq<I...>, T...> : Leaf<I, T>... { constexpr TupB(T... t) : Leaf<I, T>{ t }... {} }; template <class... T> struct Tup : TupB<Seq<0, 1>, T...> { using TupB<Seq<0, 1>, T...>::TupB; };
template <int I, class T> constexpr T &get(Leaf<I, T> &l) { return l.v; }
extern int q0;
int main() { extern int one(); printf("%d\n", one()); Tup<int, double> t(1, 2.5); get<0>(t) = 7; printf("%d %g\n", get<0>(t), get<1>(t)); }
template <class T, int I> T &byt(Leaf<I, T> &l) { return l.v; } struct Two : Leaf<3, char>, Leaf<7, long> { }; int one() { Two t; byt<char>(t) = 'c'; byt<long>(t) = 5; get<3>(t)++; return byt<char>(t) + (int)get<7>(t); } struct Dd : Two { }; static int q = one();
