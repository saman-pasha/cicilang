// hidden friends whose results are classes, beside the file's own functions, another class's and std::'s of their names (1.6.196)
extern "C" int printf(const char *, ...);
#include <string>
struct A { int k; friend std::string nm(const A &a) { return "A" + std::to_string(a.k); } friend std::string to_string(const A &a) { return "a" + std::to_string(a.k); } };
struct B { int k; friend std::string nm(const B &a) { return "B" + std::to_string(a.k); } friend double wt(const B &b) { return b.k / 2.0; } };
std::string nm(double d) { return "D" + std::to_string((int)d); }
double wt(const A &a) { return a.k / 4.0; }
template <class T> struct Q { T t; friend std::string nm(const Q &q) { return "Q" + std::to_string(q.t); } friend double wt(const Q &q) { return q.t / 8.0; } };
int f1() { Q<int> q{3}; return (int)nm(q).size() + (int)(wt(q) * 8); }
int f2() { Q<int> q{3}; Q<short> s{5}; printf("%s %s %g %g\n", nm(q).c_str(), nm(s).c_str(), wt(q), wt(s)); return 0; }
int main() { A a{1}; B b{2}; printf("%s %s %s\n", nm(a).c_str(), nm(b).c_str(), nm(3.5).c_str()); printf("%g %g\n", wt(a), wt(b)); printf("%d %d\n", f1(), f2());
    printf("%s\n", to_string(a).c_str()); using std::to_string; printf("%s %s\n", to_string(5).c_str(), to_string(a).c_str()); }
