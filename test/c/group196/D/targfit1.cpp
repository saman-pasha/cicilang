// a written argument whose value its parameter's type does not take makes the candidate none
template <int N> int f() { return N; } int n; const int c = 300; constexpr double d = 2;
int a1 = f<n>();
int a2 = f<1.5>();
int a3 = f<int>();
template <char C> int g(); int a4 = g<300>();
int a5 = g<c>();
int a6 = f<d>();
template <unsigned U> int h(); int a7 = h<-1>();
template <bool B> int k(); int a8 = k<2>();
template <int *P> int p(); int a9 = p<0>();
template <const char *S> int q(); int a10 = q<"a">();
template <char C> int g2(int); template <char C> int g2(char); int b2 = g2<300>(1);
