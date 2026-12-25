#include <type_traits>
#include <cstdio>
#include <vector>
#include <string>
#include <optional>
#include <tuple>
struct N { N(int); };
struct Zz { N n; };
struct Zr { int &r; };
struct Zc { const int k; };
struct Zd { const int k = 3; };
struct Ze { std::string s; int k; };
struct Zf { Ze e; Zd d; };
struct Zv { virtual int f() { return 0; } };
struct Zp { int a; Zp() = default; Zp(int); };
struct Zq { int a; Zq() {} };
struct Zs : Zp { int b; };
struct Zt : Zq { };
struct Zu { Zp p[3]; };
struct Zw { Zq p[3]; };
struct Zx { ~Zx() = delete; };
struct Zy { Zx x; };
struct Za : virtual Zp {};
template <class T> struct Zm { T t; Zm() = default; Zm(int, int) {} };
struct Zn { Zn() noexcept(false) {} };
struct Zo { Zn n; };
struct Zg { Zn n; Zg() = default; Zg(int); };
#define P(T) printf(#T " %d%d%d\n", std::is_default_constructible<T>::value, std::is_trivially_default_constructible<T>::value, std::is_nothrow_default_constructible<T>::value)
int main() {
    P(N); P(Zz); P(Zr); P(Zc); P(Zd); P(Ze); P(Zf); P(Zv); P(Zp); P(Zq); P(Zs); P(Zt); P(Zu); P(Zw); P(Zx); P(Zy); P(Za);
    P(Zm<int>); P(Zm<N>); P(Zm<std::string>); P(Zn); P(Zo); P(Zg); P(Zp[3]); P(Zq[2]); P(N[2]); P(int[4]); P(int &); P(const int); P(void);
    P(std::vector<N>); P(std::optional<N>); P(std::string); using Tp = std::tuple<N>; P(Tp); using Tq = std::tuple<int, Zp>; P(Tq); using Pr = std::pair<N, int>; P(Pr); using Pq = std::pair<Ze, int>; P(Pq);
}
