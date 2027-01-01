// members' arrays given lists of every valid form, elided braces among them
#include <string>
#include <vector>
#include <array>
struct P { int x, y; }; const int N = 3; typedef int A2[2];
struct R { int a[2] = {1, 2}; char s[4] = "abc"; char t[4] = {"abc"}; char u[2] = {'a', 'b'}; int m[2][2] = {1, 2, 3, 4}; P p[2] = {1, 2, 3, 4}; P q[2] = {{1, 2}, {3}}; int z[N] = {1, 2, 3}; int e[2] = {}; std::string w[2] = {"a", "b"};
  const char *n[2] = {"a", "b"}; std::vector<int> v = {1, 2, 3, 4}; std::array<int, 3> ar = {1, 2, 3}; int i = {3}; int *ip = {nullptr}; A2 aa = {5, 6}; int k = 1; int kk[2] = {k, k + 1}; std::pair<int, int> pr = {1, 2}; wchar_t ws[3] = L"ab"; };
struct Q { int a[2]; P p; std::string s[2]; Q() : a{1, 2}, p{1, 2}, s{"x", "y"} {} Q(int) : a() {} };
template<class T, int K> struct Tp { T a[K] = {1, 2}; }; struct U { union { int a[2] = {1, 2}; long l; }; };
int main() { R r; Q q, q2(1); Tp<int, 2> t; U u; return r.a[1] + r.kk[1] + q.a[0] + t.a[1] + u.a[0] + (int)r.v.size() + r.p[1].y + r.m[1][1] - 2 - 2 - 1 - 2 - 1 - 4 - 4 - 4; }
