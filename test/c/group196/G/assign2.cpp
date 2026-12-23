#include <cstdio>
#include <string>
struct P { std::string a[2]; int k; }; struct Q { P p; };
int main() { P p{{"one is a long string that is on the heap", "two"}, 1}, q{{"three is a long string that is on the heap", "four"}, 2}; p = q; q.a[0][0] = 'X'; std::printf("%s %s %d\n", p.a[0].c_str(), p.a[1].c_str(), p.k); P r = p; r = static_cast<P &&>(q); std::printf("%s\n", r.a[0].c_str()); Q x{q}, y{p}; x = y; std::printf("%s\n", x.p.a[1].c_str()); }
