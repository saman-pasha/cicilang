struct T { int a() const { auto l = [this] { return e(); }; return l(); }
 int b() const { return e(); } int c() const { return this->e(); } int d() const { auto l = [this] { return this->e(); }; return l(); }
 int e(); int f(); int f(int); int g() const { auto l = [this] { return f(); }; return l() + f(); } int h() const { return [&] { return [&] { return e(); }(); }(); } };
struct U { int e(); }; int k(const U &u) { auto l = [&] { return u.e(); }; auto m = [u] { return u.e(); }; return l() + m(); }
int main() { }
