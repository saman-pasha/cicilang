struct B2 { int operator()(int) { return 2; } int operator+(int) { return 1; } };
struct B3 { int operator()(const char *) { return 3; } int operator+(const char *) { return 5; } };
struct D : B2, B3 { using B2::operator(); using B3::operator(); using B2::operator+; using B3::operator+; };
template <class... F> struct Ov : F... { using F::operator()...; };
struct G : B2 { int operator+(double) { return 9; } };
struct V1 : virtual B2 {}; struct V2 : virtual B2 {}; struct V3 : V1, V2 {};
int main() { D d; Ov<B2, B3> o; G g; V3 v; return d(1) + d("x") + o(1) + o("x") + (d + 1) + (d + "x") + (g + 1) + v(1) + (v + 1) - 28; }
