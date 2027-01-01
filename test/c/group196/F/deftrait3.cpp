#include <type_traits>
#include <tuple>
#include <cstdio>
struct N { N(int); };
#define P(T) printf(#T " %d%d%d\n", std::is_default_constructible<T>::value, std::is_trivially_default_constructible<T>::value, std::is_nothrow_default_constructible<T>::value)
int main() { using Ta = std::tuple<N>[2]; using Tb = std::tuple<int>[2]; using U = int[]; using V = int[2][3]; using W = N[2][3]; P(Ta); P(Tb); P(U); P(V); P(W); }
