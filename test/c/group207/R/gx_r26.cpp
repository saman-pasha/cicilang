struct A { int t{}; int go() { auto c = [this]() -> const A & { return *this; }; auto d = [*this]() -> const A & { return *this; }; auto e = [&]() -> const A & { return *this; }; auto f = [=]() -> A && { return static_cast<A &&>(*this); }; t = 3; return c().t + d().t + e().t + f().t; } };
int main() { A a; return a.go() - 9; }
