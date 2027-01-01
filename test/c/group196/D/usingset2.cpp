#include <cstdio>
#include <string>
#include <memory>
struct A { std::string n = "a"; virtual std::string f(std::string s) { return n + s; } std::string f(int k) { return n + std::to_string(k); } virtual void owned(std::unique_ptr<int> p) { printf("own %d\n", *p); } void owned(int k) { printf("k %d\n", k); } virtual ~A() = default; };
struct B : A { using A::f; using A::owned; std::string f(const char *a, const char *b) { return std::string(a) + b + n; } void owned(char) { puts("ch"); } };
struct C : B { std::string f(std::string s) override { return "C" + s; } void owned(std::unique_ptr<int> p) override { printf("cown %d\n", *p + 1); } using B::f; using B::owned; };
struct Base { template <class T> int t(T) { return 1; } int t(int) { return 2; } static int st(double) { return 3; } protected: int hid(int) { return 4; } }; struct Der : Base { using Base::t; using Base::st; using Base::hid; int t(const char *) { return 5; } static int st(int) { return 6; } int hid(char) { return 7; } };
struct Op { int operator()(int) const { return 1; } virtual int operator()(double) const { return 2; } int operator[](int) const { return 3; } virtual ~Op() {} }; struct Op2 : Op { using Op::operator(); using Op::operator[]; int operator()(const char *) const { return 4; } int operator[](const char *) const { return 5; } };
struct Mix : Base, Op { using Base::t; using Op::operator(); int operator()() const { return 9; } };
int main() { B b; C c; B &r = c; printf("%s %s %s\n", b.f("x").c_str(), b.f(7).c_str(), b.f("p", "q").c_str()); printf("%s %s %s %s\n", r.f("x").c_str(), r.f(7).c_str(), c.f("y").c_str(), c.f(8).c_str()); b.owned(std::make_unique<int>(3)); b.owned(4); b.owned('c'); r.owned(std::make_unique<int>(3)); c.owned(std::make_unique<int>(5)); c.owned(6);
  Der d; printf("%d %d %d %d %d %d\n", d.t(1), d.t(2.5), d.t("s"), d.st(1), Der::st(2.5), d.st(2.5)); printf("%d %d\n", d.hid(1), d.hid('c')); Op2 o; const Op2 &co = o; printf("%d %d %d %d %d\n", o(1), o(2.5), o("s"), co[1], o["s"]); Mix m; printf("%d %d %d %d\n", m(), m(1), m(1.5), m.t(1)); int (Der::*pt)(int) = &Der::t; int (*ps)(double) = &Der::st; printf("%d %d\n", (d.*pt)(1), ps(1)); return 0; }
